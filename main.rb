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
    total = 0.0
    courses.each do |course|
        course_name = course['name']
        enrollments = course['enrollments']
        next unless enrollments && enrollments.any?

        enrollment = enrollments.find { |x| x['type'] == 'student'}
        next unless enrollment

        grade = enrollment['computed_current_grade'] || 'N/A'
        

        #adds the corresponding gpa to total and adds up how many classes youve taken ommiting classes with N/A as a grade and Pass fail courses as they do not impact GPA
        case grade
        when /^A$/
            total = total + 4.0
            counter = counter + 1
            puts "#{counter}. Class: #{course_name}, Grade: #{grade}" 
        when /^A-$/
            total = total + 3.7
            counter = counter + 1
            puts "#{counter}. Class: #{course_name}, Grade: #{grade}" 
        when /^B\+$/
            total = total + 3.3
            counter = counter + 1
            puts "#{counter}. Class: #{course_name}, Grade: #{grade}" 
        when /^B$/
            total = total + 3.0
            counter = counter + 1
            puts "#{counter}. Class: #{course_name}, Grade: #{grade}" 
        when /^B-$/
            total = total + 2.7
            counter = counter + 1
            puts "#{counter}. Class: #{course_name}, Grade: #{grade}" 
        when /^C\+$/
            total = total + 2.3
            counter = counter + 1
            puts "#{counter}. Class: #{course_name}, Grade: #{grade}" 
        when /^C$/
            total = total + 2.0
            counter = counter + 1
            puts "#{counter}. Class: #{course_name}, Grade: #{grade}" 
        when /^C-$/
            total = total + 1.7
            counter = counter + 1
            puts "#{counter}. Class: #{course_name}, Grade: #{grade}" 
        when /^D\+$/
            total = total + 1.3
            counter = counter + 1
            puts "#{counter}. Class: #{course_name}, Grade: #{grade}" 
        when /^D$/
            total = total + 1
            counter = counter + 1
            puts "#{counter}. Class: #{course_name}, Grade: #{grade}" 
        when /^E$/ #an E adds 0.0 to a gpa so I didn't bother adding it
            counter = counter + 1
            puts "#{counter}. Class: #{course_name}, Grade: #{grade}" 
        end
    end
    gpa = total / counter
    finalGpa = gpa.truncate(2)
    puts "Unweighted GPA is: #{finalGpa}"
else
    puts "Error connecting to canvas: error code #{resp.code}"
end


