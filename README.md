<div align="center" style="background-color:#0d1117;"><img alt="Velozient's logo" src="https://github.com/user-attachments/assets/8783a0b0-b198-4cd9-9be4-b43617e7f184"/></div>

# SV Coding Challenge

> [!Warning]
> This challenge is owned by a **Velozient client** and its content is confidential

## Overview

The point of this exercise is to see how you think through problems and design solutions. It's important that the solution you provide meets all the requirements as well as demonstrates clean code and a polished solution.

## Original FizzBuzz Problem

Write a program to output the first 100 numbers except where the is a multiple of 3 or 5. When the number is a multiple of 3 print "Fizz", when the number is a multiple of 5, print "Buzz", when the number is a multiple of both 3 and 5, print "FizzBuzz".

Example output:

```txt
1
2
Fizz
4
Buzz
...
97
98
Fizz
Buzz
```

## FizzBuzz With A Twist Requirements

1. Create a library called TwistedFizzBuzz (you can do it in Ruby or C#) that can:

- Accept input for a range of numbers and returns their FizzBuzz output. For example: 1-50; 1-4,000,000,000; or (-2)-(-37)

- Accept input of a non-sequential set of numbers and returns their FizzBuzz output. For example: -5, 6, 300, 12, 15

- Accept input for alternative tokens instead of "Fizz" and "Buzz" and alternative divisors instead of 3 and 5. For example: 7, 17, and 3 would use "Poem", "Writer", and "College". 119 would output "PoemWriter", 51 would output "WriterCollege", 21 would output "PoemCollege, and 357 would output "PoemWriterCollege"

- Accept input for API generated tokens provided by [https://smartvault-interview-webapi-1-0-0.onrender.com/](https://smartvault-interview-webapi-1-0-0.onrender.com/)

2. Write a console application (or equivalent runnable entry point) that uses the TwistedFizzBuzz library to solve the standard FizzBuzz Problem.

3. Write another console application (or equivalent runnable entry point) that uses the TwistedFizzBuzz library to do the following:

- Output values from -20 to 127

- For multiples of 5 print "Fizz"

- For multiples of 9 print "Buzz"

- For multiples of 27 print "Bar"

- For multiples where more than one number from above matches, print the appropriate concatenated tokens

4. Include tests for the TwistedFizzBuzz library and anything else you deem appropriate, covering edge cases.

5. Commit your code to this Github repository

## Guidelines

- The final solution should have at least 4 components: the TwistedFizzBuzz library, the two runnable entry points, and at least one test suite. But don't limit yourself to that

- The runnable entry points should not require any arguments or user input, just output to the console per the above requirements

- You are free to choose Ruby or C# to complete the challenge, so go with whatever you're comfortable with. PLEASE ADD the appropriate `.gitignore` file

- Use good judgement and keep things as simple as necessary, but do make sure the submission does not feel unfinished or thrown together

- Ensure proper error handling and think about time execution and memory usage

- This should take a few hours to complete

## Quality guide

Remember to:

- Take care of code organization, following best practices on code design
- Analyze your solution and ensure proper validation to avoid unexpected exceptions
- Think about time execution and memory management
- Cover edge cases in your tests, such as unexpected exceptions

## Submission instructions

Code your solution in the `main` branch of this repository.

When you finish the challenge, please inform your contact at Velozient.
