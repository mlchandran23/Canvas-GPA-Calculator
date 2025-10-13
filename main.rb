require 'dotenv/load'
require 'httparty'
require 'json'


THE_URL = "https://osu.instructure.com/api/v1"
ACCESS_TOKEN = ENV['ACCESS_TOKEN']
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

# gpa reaction --> Creates a web page reacting to your GPA
def reactToGPA(finalGpa)

    #Finds an apropriate reaction based on GPA
    reaction = ""

    case
    when finalGpa < 2
        reaction = "face-sick"
    when finalGpa < 3
        reaction = "face-negative"
    when finalGpa < 3.5
        reaction = "face-neutral"
    when finalGpa <= 4
        reaction = "face-positive"
    end

    #Gets a random emoji from a groupbased on the reaction
    emoji_response = HTTParty.get("https://emojihub.yurace.pro/api/random/group/#{reaction}")
    
    if emoji_response.code == 200

        #Gets the unicode from the response and prints the result
        parsed_emoji_response = JSON.parse(emoji_response.body)
        
        unicode = parsed_emoji_response['unicode'][0]

        hex_code = unicode.sub('U+', '')
        emoji = hex_code.to_i(16).chr('UTF-8')
        puts "Incoming GPA reaction...."
        puts "#{emoji}"

    else
        puts "error connecting to emoji hub: Response code #{resp.code}"
    end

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
            
            reactToGPA(gpa)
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

