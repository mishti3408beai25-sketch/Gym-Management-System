-- Extracted and organized from the uploaded Gym_Management_dbms.pdf (Phase 3).

CREATE DATABASE GymManagement;
 USE GymManagement;

 CREATE TABLE Member (
    Member_ID INT PRIMARY KEY,
    First_Name VARCHAR(40) NOT NULL,
    Last_Name VARCHAR(40),
    Date_of_Birth DATE,
    Gender VARCHAR(15),
    Phone VARCHAR(15) NOT NULL,
    Email VARCHAR(100),
    Address VARCHAR(200),
    Registration_Date DATE NOT NULL,
    Emergency_Contact VARCHAR(20)
 );

 CREATE TABLE Trainer (
    Trainer_ID INT PRIMARY KEY,
    Trainer_Name VARCHAR(100) NOT NULL,
    Specialization VARCHAR(100),
    Qualification VARCHAR(100),
    Phone VARCHAR(15) NOT NULL,
    Email VARCHAR(100),
    Experience_Years INT CHECK (Experience_Years >= 0),
    Salary DECIMAL(10,2) CHECK (Salary >= 0)
 );





 CREATE TABLE Membership_Plan (
    Plan_ID INT PRIMARY KEY,
    Plan_Name VARCHAR(60) NOT NULL UNIQUE,
    Duration_Months INT NOT NULL CHECK (Duration_Months > 0),
    Plan_Fee DECIMAL(10,2) NOT NULL CHECK (Plan_Fee >= 0),
    Plan_Type VARCHAR(30),
    Description VARCHAR(255)
 );

 CREATE TABLE Membership (
    Membership_ID INT PRIMARY KEY,
    Member_ID INT NOT NULL,
    Plan_ID INT NOT NULL,
    Start_Date DATE NOT NULL,
    End_Date DATE NOT NULL,
    Membership_Status VARCHAR(20) NOT NULL,
    Join_Date DATE NOT NULL,
    FOREIGN KEY (Member_ID) REFERENCES Member(Member_ID),
    FOREIGN KEY (Plan_ID) REFERENCES Membership_Plan(Plan_ID),
    CHECK (End_Date >= Start_Date),
    CHECK (Membership_Status IN ('Active','Expired','Suspended','Cancelled'))
 );

 CREATE TABLE Workout_Plan (
    Workout_Plan_ID INT PRIMARY KEY,
    Member_ID INT NOT NULL,
    Trainer_ID INT NOT NULL,
    Plan_Name VARCHAR(80) NOT NULL,
    Goal VARCHAR(100),
    Created_Date DATE NOT NULL,
    Duration_Weeks INT NOT NULL CHECK (Duration_Weeks > 0),
    Instructions VARCHAR(255),
    FOREIGN KEY (Member_ID) REFERENCES Member(Member_ID),
    FOREIGN KEY (Trainer_ID) REFERENCES Trainer(Trainer_ID)
 );

 CREATE TABLE Exercise (
    Exercise_ID INT PRIMARY KEY,
    Exercise_Name VARCHAR(80) NOT NULL UNIQUE,
    Exercise_Type VARCHAR(50),
    Muscle_Group VARCHAR(60),
    Difficulty_Level VARCHAR(20),
    Description VARCHAR(255),
    CHECK (Difficulty_Level IN ('Beginner','Intermediate','Advanced'))
 );

 CREATE TABLE Workout_Plan_Exercise (
    Workout_Plan_ID INT NOT NULL,
    Exercise_ID INT NOT NULL,
    Sets INT,
    Repetitions INT,
    Duration INT,
    Rest_Time INT,
    Instructions VARCHAR(255),
    PRIMARY KEY (Workout_Plan_ID, Exercise_ID),
    FOREIGN KEY (Workout_Plan_ID) REFERENCES Workout_Plan(Workout_Plan_ID),
    FOREIGN KEY (Exercise_ID) REFERENCES Exercise(Exercise_ID)
 );

 CREATE TABLE Workout_Session (
    Session_ID INT PRIMARY KEY,
    Member_ID INT NOT NULL,
    Trainer_ID INT NOT NULL,
    Session_Date DATE NOT NULL,
    Start_Time TIME NOT NULL,
    End_Time TIME NOT NULL,
    Session_Type VARCHAR(40),
    Session_Status VARCHAR(20) NOT NULL,
    FOREIGN KEY (Member_ID) REFERENCES Member(Member_ID),
    FOREIGN KEY (Trainer_ID) REFERENCES Trainer(Trainer_ID),
    CHECK (End_Time >= Start_Time),
    CHECK (Session_Status IN ('Scheduled','Completed','Cancelled','No-Show'))
 );





7. SQL CREATE TABLE Statements (continued)
 CREATE TABLE Attendance (
    Attendance_ID INT PRIMARY KEY,
    Member_ID INT NOT NULL,
    Attendance_Date DATE NOT NULL,
    Check_In_Time TIME,
    Check_Out_Time TIME,
    Attendance_Status VARCHAR(15) NOT NULL,
    FOREIGN KEY (Member_ID) REFERENCES Member(Member_ID),
    CHECK (Attendance_Status IN ('Present','Absent','Late'))
 );

 CREATE TABLE Fitness_Assessment (
    Assessment_ID INT PRIMARY KEY,
    Member_ID INT NOT NULL,
    Assessment_Date DATE NOT NULL,
    Height DECIMAL(5,2) CHECK (Height > 0),
    Weight DECIMAL(6,2) CHECK (Weight > 0),
    Body_Fat_Percentage DECIMAL(5,2) CHECK (Body_Fat_Percentage >= 0),
    BMI DECIMAL(5,2),
    Fitness_Level VARCHAR(40),
    Remarks VARCHAR(255),
    FOREIGN KEY (Member_ID) REFERENCES Member(Member_ID)
 );

 CREATE TABLE Invoice (
    Invoice_ID INT PRIMARY KEY,
    Member_ID INT NOT NULL,
    Invoice_Date DATE NOT NULL,
    Total_Amount DECIMAL(10,2) NOT NULL CHECK (Total_Amount >= 0),
    Discount DECIMAL(10,2) DEFAULT 0 CHECK (Discount >= 0),
    Tax DECIMAL(10,2) DEFAULT 0 CHECK (Tax >= 0),
    Net_Amount DECIMAL(10,2) NOT NULL CHECK (Net_Amount >= 0),
    Invoice_Status VARCHAR(20) NOT NULL,
    FOREIGN KEY (Member_ID) REFERENCES Member(Member_ID),
    CHECK (Invoice_Status IN ('Unpaid','Partially Paid','Paid','Cancelled'))
 );

 CREATE TABLE Payment (
    Payment_ID INT PRIMARY KEY,
    Invoice_ID INT NOT NULL,
    Payment_Date DATE NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount >= 0),
    Payment_Method VARCHAR(20) NOT NULL,
    Transaction_Reference VARCHAR(80),
    Payment_Status VARCHAR(20) NOT NULL,
    FOREIGN KEY (Invoice_ID) REFERENCES Invoice(Invoice_ID),
    CHECK (Payment_Method IN ('Cash','Card','UPI','Bank Transfer')),
    CHECK (Payment_Status IN ('Pending','Completed','Failed','Refunded'))
 );


8. SQL INSERT Statements
 INSERT INTO Member VALUES
 (101,'Aarav','Sharma','2002-04-12','Male','9876500001','aarav@example.com','Sector 15, City','2026-01-05','9876500091'),
 (102,'Meera','Kaur','2001-08-21','Female','9876500002','meera@example.com','Model Town, City','2026-02-10','9876500092'),
 (103,'Kabir','Singh','2003-01-17','Male','9876500003','kabir@example.com','Green Park, City','2026-03-02','9876500093');

 INSERT INTO Trainer VALUES
 (201,'Rohan Mehta','Strength Training','Certified Fitness Trainer','9876510001','rohan@example.com',5,35000),
 (202,'Simran Gill','Yoga and Flexibility','Yoga Certification','9876510002','simran@example.com',4,32000);

 INSERT INTO Membership_Plan VALUES
 (301,'Monthly',1,1500,'Standard','One-month gym access'),
 (302,'Quarterly',3,4000,'Standard','Three-month gym access'),
 (303,'Annual',12,12000,'Premium','Twelve-month gym access');

 INSERT INTO Membership VALUES
 (401,101,301,'2026-01-05','2026-02-04','Expired','2026-01-05'),
 (402,102,302,'2026-02-10','2026-05-09','Expired','2026-02-10'),
 (403,103,303,'2026-03-02','2027-03-01','Active','2026-03-02');

 INSERT INTO Workout_Plan VALUES
 (501,101,201,'Strength Basics','Strength','2026-01-06',8,'Follow trainer guidance'),
 (502,102,202,'Flexibility Plan','Flexibility','2026-02-11',6,'Perform movements carefully');

 INSERT INTO Exercise VALUES
 (601,'Squat','Strength','Legs','Beginner','Basic lower-body exercise'),
 (602,'Push-up','Strength','Chest','Beginner','Body-weight upper-body exercise'),
 (603,'Plank','Core','Abdominals','Intermediate','Core stability exercise');

 INSERT INTO Workout_Plan_Exercise VALUES
 (501,601,3,12,0,60,'Maintain controlled form'),





 (501,602,3,10,0,45,'Use comfortable range'),
 (502,603,3,0,30,30,'Hold for the stated duration');

 INSERT INTO Workout_Session VALUES
 (701,101,201,'2026-04-01','08:00:00','09:00:00','Personal Training','Completed'),
 (702,102,202,'2026-04-02','10:00:00','10:45:00','Yoga','Completed'),
 (703,103,201,'2026-04-03','17:00:00','18:00:00','Strength Training','Scheduled');

 INSERT INTO Attendance VALUES
 (801,101,'2026-04-01','07:55:00','09:05:00','Present'),
 (802,102,'2026-04-02','09:55:00','10:50:00','Present'),
 (803,103,'2026-04-03','16:55:00',NULL,'Late');

 INSERT INTO Fitness_Assessment VALUES
 (901,101,'2026-04-01',170.00,68.00,18.50,23.53,'Good','Initial assessment'),
 (902,102,'2026-04-02',160.00,55.00,24.00,21.48,'Good','Initial assessment');

 INSERT INTO Invoice VALUES
 (1001,101,'2026-01-05',1500,0,0,1500,'Paid'),
 (1002,102,'2026-02-10',4000,200,0,3800,'Partially Paid'),
 (1003,103,'2026-03-02',12000,1000,0,11000,'Unpaid');

 INSERT INTO Payment VALUES
 (1101,1001,'2026-01-05',1500,'UPI','TXN-GYM-001','Completed'),
 (1102,1002,'2026-02-10',2000,'Card','TXN-GYM-002','Completed');


9. SQL Verification and JOIN Queries
9.1 Verify table creation and contents
 SHOW TABLES;
 SELECT * FROM Member;
 SELECT * FROM Trainer;
 SELECT * FROM Membership_Plan;
 SELECT * FROM Membership;
 SELECT * FROM Workout_Plan;
 SELECT * FROM Exercise;
 SELECT * FROM Workout_Plan_Exercise;
 SELECT * FROM Workout_Session;
 SELECT * FROM Attendance;
 SELECT * FROM Fitness_Assessment;
 SELECT * FROM Invoice;
 SELECT * FROM Payment;

 DESCRIBE Member;
 DESCRIBE Workout_Plan_Exercise;
 SHOW CREATE TABLE Membership;
 SHOW CREATE TABLE Payment;

9.2 Display member membership details
 SELECT M.Member_ID, M.First_Name, M.Last_Name,
        MP.Plan_Name, MS.Start_Date, MS.End_Date, MS.Membership_Status
 FROM Membership MS
 JOIN Member M ON MS.Member_ID = M.Member_ID
 JOIN Membership_Plan MP ON MS.Plan_ID = MP.Plan_ID;

9.3 Display workout plan with its exercises
 SELECT WP.Workout_Plan_ID, WP.Plan_Name, E.Exercise_Name,
        WPE.Sets, WPE.Repetitions, WPE.Duration, WPE.Rest_Time
 FROM Workout_Plan WP
 JOIN Workout_Plan_Exercise WPE
   ON WP.Workout_Plan_ID = WPE.Workout_Plan_ID
 JOIN Exercise E ON WPE.Exercise_ID = E.Exercise_ID;

9.4 Other useful queries
 -- Members with active memberships
 SELECT M.First_Name, M.Last_Name, MP.Plan_Name
 FROM Member M
 JOIN Membership MS ON M.Member_ID = MS.Member_ID
 JOIN Membership_Plan MP ON MS.Plan_ID = MP.Plan_ID
 WHERE MS.Membership_Status = 'Active';

 -- Attendance count for each member
 SELECT M.Member_ID, M.First_Name, COUNT(A.Attendance_ID) AS Visits
 FROM Member M LEFT JOIN Attendance A ON M.Member_ID = A.Member_ID
 GROUP BY M.Member_ID, M.First_Name;

 -- Total completed payments received
 SELECT SUM(Amount) AS Total_Received
 FROM Payment WHERE Payment_Status = 'Completed';

 -- Workout sessions conducted by each trainer
 SELECT T.Trainer_Name, COUNT(S.Session_ID) AS Sessions




 FROM Trainer T LEFT JOIN Workout_Session S
 ON T.Trainer_ID = S.Trainer_ID
 GROUP BY T.Trainer_ID, T.Trainer_Name;
