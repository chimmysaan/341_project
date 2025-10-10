🚗 Smart Car Parking and Management System
📘 Project Overview

This project is a microprocessor-based car parking and management system designed to automate vehicle entry, exit, slot allocation, and admin operations such as car wash management and secure login.
The system combines hardware logic with efficient data handling to enhance parking efficiency, security, and user convenience.


⚙️ Features
🚘 Parking Management
1. Vehicle Entry and Exit
2. Users can securely enter and exit their cars through a controlled system interface.
3. Token-Based System
4. Each vehicle is assigned a unique token for parking identification and retrieval.
5. Capacity Management
6. The parking lot can accommodate up to 10 cars.
7. Slot Tracking
8. Displays the status of available slots and total number of vehicles currently parked.
9. Smart Slot Allocation
10. Automatically assigns the first available slot to incoming vehicles.


🔧 Administrative Features
1. Admin Login & Registration
2. Includes a secure login/registration system for administrators.
3. Password Encryption
4. Only authorized users (maximum two admins) can access the management panel.


🧽 Car Wash Management
1. Car Wash Option
2. Maintains a record of vehicles opting for the car wash service.
3. License Plate Management
4. Accepts and stores 6-digit vehicle license plate numbers.
5. Search Functionality
6. Enables admin to search vehicles by license plate number for car wash operations or parking details.

🧠 System Workflow

1. User arrives: system checks parking availability.
2. Slot available: token generated → slot assigned → status updated.
3. Vehicle exit: token verified → slot released → count updated.
4. Admin access: allows secure login, car wash management, and record lookup.

🔩 Hardware / Software Requirements

Microprocessor / Microcontroller: 8086 
Programming Language: Assembly
was made using emu8086
Storage: EEPROM or simulated memory for token and license data

Components: Sensors, switches, LEDs, keypad, buzzer
