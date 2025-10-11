require 'dotenv/load'
require 'httparty'
require 'json'

THE_URL = "https://osu.instructure.com/api/v1"
ACCESS_TOKEN = ENV['ACCESS_TOKEN']
HEADERS = {
    "Authorization" => "Bearer #{ACCESS_TOKEN}"
}

resp = HTTParty.get("#{THE_URL}/users/self/courses?per_page=100&include[]=enrollments&include[]=total_scores", headers: HEADERS)

if(resp.code == 200)
    courses = JSON.parse(resp.body)
    counter = 0
    courses.each do |course|
        course_name = course['name']
        enrollments = course['enrollments']
        next unless enrollments && enrollments.any?

        enrollment = enrollments.find { |x| x['type'] == 'student'}
        next unless enrollment

        grade = enrollment['computed_current_grade'] || 'N/A'
        counter = counter + 1 
        puts "#{counter}. Class: #{course_name}, Grade: #{grade}" 
    end
else
    puts "Error connecting to canvas: error code #{resp.code}"
end


