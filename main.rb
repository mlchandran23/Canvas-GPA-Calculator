require 'dotenv/load'
require 'httparty'
require 'json'

#GET to connect to canvas
response = HTTParty.get("https://canvas.instructure.com/api/v1/courses?access_token=#{ENV['ACCESS_TOKEN']}")

#if successful connection
if response.code == 200

    courses = JSON.parse(response.body)

    courses.each_with_index do |course, i|
        puts "#{i + 1}. Name: #{course['name']}"

    end
else
    puts "error connecting to canvas: Response code #{response.code}"
end