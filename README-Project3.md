# Project3-Group3
## Installation Instructions:
The user must run bundle install within their Linux environment and install HTTParty for the program to run. 
Furthermore, the User must save a Canvas API key in their .env file under the variable name "ACCESS_TOKEN" to properly interact with the Canvas API.

## Code prompts user with 4 options:

### Choice 1 (GPA Calc): 
The program uses ACCESS_KEY to get access to course data under the user's ID, then checks the current grade for each course taken, calculating the GPA based on the letter grade represented. Along with getting your GPA the first option also prints a reaction to your GPA in the form of an emoji. This is done via the reactToGPA method.

### Choice 2 (Find Grade For Certain Class): 
This choice allows the user to type in a certain class name and returns their grade and a fun cat fact along with it. 

### Choice 3 (Find Classes):
This choice gives the user a list of all the classes they have taken and the classes they are currently taking. 

### Choice 4 (Find Upcoming Assignments For Certain Class):
This choice allows the user to enter a certain class based off of its course code (ie. CSE 3901) and prints the assignments that are due in the future.
