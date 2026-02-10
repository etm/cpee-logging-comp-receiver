# This file is part of CPEE-LOGGING-COMP-RECEIVER.
#
# CPEE-LOGGING-COMP-RECEIVER is free software: you can redistribute it and/or
# modify it under the terms of the GNU Lesser General Public License as
# published by the Free Software Foundation, either version 3 of the License,
# or (at your option) any later version.
#
# CPEE-LOGGING-COMP-RECEIVER is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU Lesser
# General Public License for more details.
#
# You should have received a copy of the GNU Lesser General Public License
# along with CPEE-LOGGING-COMP-RECEIVER (file LICENSE in the main directory).
# If not, see <http://www.gnu.org/licenses/>.

require 'rubygems'
require 'redis'
require 'json'
require 'yaml'
require 'riddl/server'
require 'time'

module CPEE
  module Logging

    SERVER = File.expand_path(File.join(__dir__,'logging.xml'))

    class Handler < Riddl::Implementation
      def response
        opts       = @a[0]
        payload    = @p[0].value.read

        yaml = Psych.load_stream(payload)
        notification = yaml.first
        instance_uuid = notification.dig('event','cpee:instance')

        header = YAML::load(File.read(opts[:template]))
        header['log']['trace']['concept:name']  ||= notification.dig('event','concept:instance')
        header['log']['trace']['cpee:instance'] ||= instance_uuid

        File.open(File.join(opts[:log_dir],instance_uuid+'.xes.yaml'),'w') do |f|
          f.puts header.to_yaml
          f.puts payload
        end
        if File.exist? File.join(opts[:log_dir],instance_uuid + '.all.xes.yaml')
          File.open(File.join(opts[:log_dir],instance_uuid+'.all.xes.yaml'),'a') do |f|
            f.puts payload
          end
        else
          File.open(File.join(opts[:log_dir],instance_uuid+'.all.xes.yaml'),'w') do |f|
            f.puts header.to_yaml
            f.puts payload
          end
        end
      end
    end

    def self::implementation(opts)
      opts[:log_dir]           ||= File.expand_path(File.join(__dir__,'logs'))
      opts[:template]          ||= File.expand_path(File.join(__dir__,'template.xes_yaml'))

      Proc.new do
        on resource do
          run Handler, opts if post 'event_in'
        end
      end
    end

  end
end
