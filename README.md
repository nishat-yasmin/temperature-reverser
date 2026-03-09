# Temperature Reverser

A MASM assembly program that reads temperature measurements from a file, converts ASCII-formatted values into signed integers, stores them in memory, and prints the readings in reverse order.

The program performs the following steps:

1. Prompts the user for the name of a file containing temperature readings  
2. Opens the file and reads the temperature data into a memory buffer  
3. Parses ASCII-formatted integers from the file  
4. Converts them to signed integer values  
5. Stores them in an `SDWORD` array  
6. Prints the temperatures **in reverse order**

The implementation uses **MASM assembly language with the Irvine32 library** and emphasizes low-level string parsing, stack-based procedure calls, and direct memory manipulation.

## Why I'm Including This Project

I’m including this project in my portfolio because it demonstrates several foundational concepts in low-level programming and computer architecture:

- writing programs in **x86 assembly language**
- manipulating memory using **register-indirect addressing**
- implementing **procedures with stack-based parameters (stdcall convention)**
- parsing ASCII data using **string primitive instructions**
- implementing **file input and output in assembly**
- designing reusable **macros for console I/O**

This project helped deepen my understanding of how higher-level programming constructs translate into low-level operations such as stack management, register usage, and memory access.

## Technologies Used

- MASM (Microsoft Macro Assembler)
- x86 Assembly Language
- Irvine32 Assembly Library

## Features

The program is organized into modular components using macros and procedures.

### Macros

- **`mGetString`**  
  Displays a prompt and reads user input from the keyboard.

- **`mDisplayString`**  
  Displays a string stored in memory.

- **`mDisplayChar`**  
  Prints a single ASCII character.

### Procedures

- **`ParseTempsFromString`**  
  Converts ASCII-formatted temperature values from the file buffer into numeric integers and stores them in an array.

- **`WriteTempsReverse`**  
  Prints the stored temperature values in reverse order, separated by a delimiter.

### File Processing

The program:

- reads temperature data from a text file
- parses positive and negative integer values
- supports configurable delimiters (such as commas or spaces)
- processes a configurable number of temperature readings per line

## Example Input

Example contents of `sample_temps.txt`:

`-3,-2,0,3,7,10,15,20,25,30,35,40,45,42,38,34,30,25,20,15,10,5,2,-1,`


## Example Output

`-1,2,5,10,15,20,25,30,34,38,42,45,40,35,30,25,20,15,10,7,3,0,-2,-3,`

The temperatures are displayed in **reverse order** compared to how they appear in the input file.

## Project Structure
```
temperature-reverser/
├── temp_reverser.asm 
├── sample_temps.txt 
└── README.md
```
