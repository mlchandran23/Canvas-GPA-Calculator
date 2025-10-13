
require 'dotenv/load'
require 'httparty'
require 'json'

#GET to connect to canvas
course_response = HTTParty.get("https://canvas.instructure.com/api/v1/courses?include[]=total_scores&per_page=100&access_token=#{ENV['ACCESS_TOKEN']}")

#creates two arrays to store final grade and credit hours for each course
grades = Array.new()
credit_hours = Array.new()

#if successful connection
if course_response.code == 200

    courses = JSON.parse(course_response.body)

    courses.each_with_index do |course, i|
	enrollment = course['enrollments'].first

	if enrollment	
		final_grade = enrollment['computed_final_score']
		
		if final_grade
			puts "#{i + 1}. Course: #{course['name']} Grade: #{enrollment['computed_final_score']}"
			grades.push(final_grade)
			puts "Credit Hours: "
			credit_hours.push(gets.chomp.to_i)
		end
	end
	
    end

    total_credit_hours = 0
    gpa = 0
    credit_hours.each_with_index do |hours, i|
	    total_credit_hours += hours

	    grade = grades.at(i)

	    case
	    when grade < 60 
		    gpa += 0 * hours	
	    when grade < 67
		    gpa += 1 * hours
	    when grade < 70
		    gpa += 1.3 * hours
	    when grade < 73
		    gpa += 1.7 * hours
	    when grade < 77
		    gpa += 2.0 * hours
	    when grade < 80
		    gpa += 2.3 * hours
	    when grade < 83
		    gpa += 2.7 * hours
	    when grade < 87
		    gpa += 3.0 * hours
	    when grade < 90
		    gpa += 3.3 * hours
	    when grade < 93
		    gpa += 3.7 * hours
	    when grade >= 93
		    gpa += 4.0 * hours
	end

    end
    
    gpa = gpa/total_credit_hours
    puts "GPA: #{gpa}"



else
    puts "error connecting to canvas: Response code #{courses__response.code}"
end
