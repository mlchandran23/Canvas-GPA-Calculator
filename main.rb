
require 'dotenv/load'
require 'httparty'
require 'json'

<<<<<<< HEAD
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
=======
THE_URL = "https://osu.instructure.com/api/v1"
ACCESS_TOKEN = ENV['API_KEY']
HEADERS = {
    "Authorization" => "Bearer #{ACCESS_TOKEN}"
}



resp = HTTParty.get("#{THE_URL}/users/self/courses?per_page=100&include[]=enrollments&include[]=total_scores", headers: HEADERS)

# choice 1 --> current gpa
def currentGPA(courses)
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

    return finalGpa
end

# chocie 2 --> See grade for specfic class taken
def findClassGrade(courses)

    # first ask the user for the specific class
    puts "Enter Class Name and Number: Example (CSE 1234)"
    studentClass = gets.chomp.upcase 

    # use regex to somehow check it with classes within json
    courses.each do |course|
        className = course['name']
        
        if course['name'].to_s.upcase.include?(studentClass)
            puts "Your grade in #{course['name']} is #{course['enrollments'][0]['computed_final_score']}"
        end


        
         
        # if course['enrollments']
        #     enrollment = course['enrollments'][0]

        #     if enrollment
        #         grade = enrollment['computed_final_score']
        #         if grade
        #             puts "#{className} #{enrollment['computed_final_score']}"
        #         end    
        #     end
        # end
            
    end

   

end

# choice 3 --> see all classes
def findClasses(courses)
    courses.each do |course|
        className = course['name']
        puts className
    end
end

#if successful connection
if resp.code == 200

    courses = JSON.parse(resp.body)

    # continuously ask user for options
    while true
        puts "Pick A Choice\n 1.) See Current GPA \n 2.) See Grade For Certain Class \n 3.) See All Classes \n 4.) Exit Program"
        choice = gets.chomp.to_i

        case choice
        when 1
            gpa = currentGPA(courses)
            puts " Your current GPA is: #{gpa}"
        when 2
            classAndGrade = findClassGrade(courses)
            #puts "Your grade for #{classAndGrade[0]} is #{classAndGrade[1]}"
        when 3
            findClasses(courses)
        when 4
            puts "Ending Program..."
            break
        else
            puts "Wrong number"
        end

        
    end
    
else
    puts "error connecting to canvas: Response code #{resp.code}"
end

>>>>>>> 51606f6e5dfd35318ad744f5223cd86e67342428
