require 'dotenv/load'
require 'httparty'
require 'json'
require 'date'


# canvas api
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
        when /^A-$/
            total = total + 3.7
            counter = counter + 1 
        when /^B\+$/
            total = total + 3.3
            counter = counter + 1 
        when /^B$/
            total = total + 3.0
            counter = counter + 1 
        when /^B-$/
            total = total + 2.7
            counter = counter + 1 
        when /^C\+$/
            total = total + 2.3
            counter = counter + 1 
        when /^C$/
            total = total + 2.0
            counter = counter + 1 
        when /^C-$/
            total = total + 1.7
            counter = counter + 1 
        when /^D\+$/
            total = total + 1.3
            counter = counter + 1 
        when /^D$/
            total = total + 1
            counter = counter + 1 
        when /^E$/ #an E adds 0.0 to a gpa so I didn't bother adding it
            counter = counter + 1 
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

    resp2 = HTTParty.get("https://meowfacts.herokuapp.com/")

    if resp2.code == 200 
        data = JSON.parse(resp2.body)

        #pattern for COURSE (1234.00|1234) with H,E,T,S suffix option
        pattern = /\A[A-Z]+ \d{4}(\.\d{2})?(H|E|T|S)?\z/

        #repeat prompt until proper input
        studentClass=nil
        until studentClass=~pattern
            puts "Enter Class Name and Number: Example (CSE 1234)"
            studentClass=gets.chomp
        end

        # use regex to somehow check it with classes within json
        courses.each do |course|
            className = course['name']
            
            if course['name'].to_s.upcase.include?(studentClass)
                puts "Your grade in #{course['name']} is #{course['enrollments'][0]['computed_current_score']}"
                puts "Enjoy this cat fact: #{data["data"][0]}"
            end
                
        end
    else 
        puts "error connecting to cat facts: Response code #{resp2.code}"
    end

   

end

# choice 3 --> see all classes
def findClasses(courses)
    courses.each do |course|
        className = course['name']
        puts className
    end
end

# choice 4 --> see upcoming assignments based on course
def findUpcomingAssignments(courses)
    #ask user for specific course
    
    #pattern for COURSE (1234.00|1234) with H,E,T,S suffix option
    pattern = /\A[A-Z]+ \d{4}(\.\d{2})?(H|E|T|S)?\z/

    #repeat prompt until proper input
    given_course=nil
    until given_course=~pattern
        puts "Enter Class Name and Number: Example (CSE 1234)"
        given_course=gets.chomp
    end

    #find course by its course code and only use the course if it matches exactly
    is_course = courses.find do |course| 
        course_code = course['course_code'].to_s.split(" ") #-> [COURSE, 1234, AU2025]
        course_code[0..1].join(" ") == given_course
    end

    id = 0
    unless is_course == nil 
        #grab course id
        id = is_course['id'].to_i
    else
        puts "Course not found"

        #exits if the course is not found
        return
    end

    #get call to get course specific assignments
    response = HTTParty.get("#{THE_URL}/users/self/courses/#{id}/assignments", headers: HEADERS)

    #if successful connection
    if response.code == 200
       assignments = JSON.parse(response.body)
       
       puts "Upcoming Assignments: "
       any_upcoming = false

       #find assignments that are upcoming and print out name and due date
       assignments.each do |assignment|
            if assignment['due_at'] != nil && DateTime.parse(assignment['due_at']) > DateTime.now
                due_date = assignment['due_at'].split("T")[0]
                name = assignment['name']
                any_upcoming = true
                puts name + " (Due on: " + due_date + ")"
            end
        end

        puts "None" unless any_upcoming
    else
        puts "error connecting to canvas: Response code #{response.code}"
    end
    
end

#if successful connection
if resp.code == 200

    courses = JSON.parse(resp.body)

    # continuously ask user for options
    while true
        puts "Pick A Choice\n 1.) See Current GPA \n 2.) See Grade For Certain Class \n 3.) See All Classes \n 4.) See Upcoming Assignments For Certain Class \n 5.) Exit Program"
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
            findUpcomingAssignments(courses)
        when 5
            puts "Ending Program..."
            break
        else
            puts "Wrong number"
        end

        
    end
    
else
    puts "error connecting to canvas: Response code #{resp.code}"
end

