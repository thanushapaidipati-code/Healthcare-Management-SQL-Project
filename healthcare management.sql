-- Healthcare Data Analysis Project
CREATE DATABASE healthcare_db;
-- Select the database for further operations
USE healthcare_db;
-- Check all tables in our healthcare database
USE healthcare_db;
SHOW TABLES;
-- Check total number of patient records
SELECT COUNT(*) AS Total_Patients
FROM clean_patients;
-- Check total number of doctor records
SELECT COUNT(*) AS Total_Doctors
FROM clean_doctors;
-- Check total number of appointment records
SELECT COUNT(*) AS Total_Appointments
FROM clean_appointments;
-- Display column names and data types
DESC clean_patients;
DESC clean_doctors;
DESC clean_appointments;
-- Analyze appointment status distribution
-- Helps identify completed, cancelled and no-show appointments
/*How many appointments are completed, cancelled, and no-show?*/
SELECT 
    AppointmentStatus,
    COUNT(*) AS Total_Appointments
FROM clean_appointments
GROUP BY AppointmentStatus
ORDER BY Total_Appointments DESC;
/*Which payment methods are most commonly used by patients?*/
-- Analyze patient payment preferences
-- Count appointments by payment method
SELECT PaymentMode,COUNT(*) AS Total_Transactions
FROM clean_appointments
GROUP BY PaymentMode
ORDER BY Total_Transactions DESC;
/*Which medical departments receive the highest number of appointments?*/
select Department,count(*)as total_appointments
from clean_appointments group by Department order by total_appointments desc;
/*Which months have the highest number of appointments?*/
select monthname(AppointmentDate)as appointment_month,count(*)as total_appointments
from clean_appointments group by month(AppointmentDate),monthname(AppointmentDate) order by month(AppointmentDate);
/*How much total revenue is generated from appointments?*/
select sum(TreatmentCost) as total_revenue,
avg(TreatmentCost) as average_cost,
max(TreatmentCost) as max_cost,
min(TreatmentCost) as min_cost from clean_appointments;
select TreatmentCost,Treatment from clean_appointments order by TreatmentCost desc limit 10;
DESC clean_appointments;
DESC clean_patients;
ALTER TABLE clean_patients
RENAME COLUMN `ï»¿PatientID` TO PatientID;
DESC clean_patients;
ALTER TABLE clean_appointments
RENAME COLUMN `ï»¿AppointmentID` TO AppointmentID;
DESC clean_appointments;
ALTER TABLE clean_doctors
RENAME COLUMN `ï»¿DoctorID` TO DoctorID;
DESC clean_doctors;
-- Display patient names with their treatment costs
SELECT p.PatientName, a.TreatmentCost
FROM clean_patients p
INNER JOIN clean_appointments a
    ON p.PatientID = a.PatientID;
    /*Which doctor handled the highest number of appointments?*/
    select DoctorName,count(*)as total_appointments group by(DoctorName) order by total_appointments desc;
    /*"I used CASE WHEN to categorize treatment costs into High, Medium and Low categories based on specified conditions."*/
    select TreatmentCost,case when TreatmentCost>=5000 then 'High_cost'
    when TreatmentCost>=2000 then 'Medium_cost'
    else 'Low_cost' end as cost_category from clean_appointments;
    select TreatmentCost from clean_appointments where TreatmentCost>(select avg(TreatmentCost)from clean_appointments);
/*CTE (Common Table Expression)*/
with average_cost as(select avg(TreatmentCost) as avg_cost from clean_appointments)
select treatment,TreatmentCost from clean_appointments where TreatmentCost>(select avg_cost from average_cost);
/*"I used ROW_NUMBER() to assign a unique sequence number to appointments within each department based on treatment cost."*/
select Department,DoctorName,TreatmentCost,row_number()over
(partition by Department order by TreatmentCost desc )as row_num 
from clean_appointments;
/*"I used RANK() to rank treatment costs within each department. Equal treatment costs receive the same rank."*/
select Department,DoctorName,TreatmentCost,rank() over(partition by Department 
order by TreatmentCost Desc)as cost_rank from clean_appointments limit 20;
/*"I used DENSE_RANK() to rank treatment costs within each department without skipping rank numbers when duplicate values occur."*/
SELECT Department,DoctorName,TreatmentCost,
    DENSE_RANK() OVER (
        PARTITION BY Department
        ORDER BY TreatmentCost DESC) AS Cost_Rank
FROM clean_appointments
LIMIT 40;
/*"I used LEFT JOIN to retrieve all patient records, including patients who do not have matching appointment records."*/
select p.PatientName,a.AppointmentDate,a.Treatment,a.TreatmentCost from clean_patients p
left join clean_appointments a
on p.PatientID=a.PatientID;
/*"I used LEFT JOIN with IS NULL to identify patients who do not have any appointment records."*/
-- Find patients without appointments
SELECT p.PatientName FROM clean_patients p
LEFT JOIN clean_appointments a
    ON p.PatientID = a.PatientID
WHERE a.PatientID IS NULL;
/*"I used LEFT JOIN and GROUP BY to calculate the total number of appointments for each patient."*/
select p.PatientName,count(a.PatientID)as total_appointments
from clean_patients p
left join clean_appointments a
on p.PatientID=a.PatientID
group by p.PatientName;
-- Find departments with more than 1000 appointments
SELECT Department,COUNT(*) AS Total_Appointments
FROM clean_appointments
GROUP BY Department
HAVING COUNT(*) > 1000
ORDER BY Total_Appointments DESC;
-- Count completed and not completed appointments
SELECT CASE
        WHEN AppointmentStatus = 'Completed'
        THEN 'Completed'
        ELSE 'Not Completed'
    END AS Status_Category,COUNT(*) AS Total
FROM clean_appointments
GROUP BY Status_Category;
-- Analyze payment method preferences
SELECT PaymentMode,COUNT(*) AS Total_Payments
FROM clean_appointments
GROUP BY PaymentMode
ORDER BY Total_Payments DESC;
/*What percentage of appointments are Completed, Cancelled, or No Show?*/
-- Calculate appointment status percentage
SELECT
    AppointmentStatus,
    COUNT(*) AS Total_Appointments,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM clean_appointments),2) AS Percentage
FROM clean_appointments
GROUP BY AppointmentStatus
ORDER BY Percentage DESC;
/*Which department has the highest average treatment cost?*/
-- Calculate average treatment cost department-wise
SELECT Department,
    ROUND(AVG(TreatmentCost), 2) AS Average_Cost FROM clean_appointments
GROUP BY Department
ORDER BY Average_Cost DESC;
-- Find top 10 highest treatment costs
SELECT DoctorName,Department,Treatment,TreatmentCost FROM clean_appointments
ORDER BY TreatmentCost DESC
LIMIT 10;
-- Calculate average patient rating for each doctor
SELECT DoctorName,ROUND(AVG(PatientRating), 2) AS Average_Rating FROM clean_appointments
GROUP BY DoctorName ORDER BY Average_Rating DESC;
/*Which payment method contributes the highest treatment revenue?*/
select PaymentMode,round(sum(TreatmentCost),2) as total_revenue
from clean_appointments group by PaymentMode order by total_revenue desc;
/*Which type of visit is most common?*/
select VisitType,count(*) as total_appointments from clean_appointments 
group by VisitType order by total_appointments desc;
/*Which city has the highest number of patient appointments?*/
select p.City,count(a.AppointmentID) as total_appointments from clean_patients p inner join clean_appointments a
on p.PatientID=a.PatientID
group by p.City order by total_appointments desc;
/*Which age group has the highest number of appointments?*/
select case when p.Age <18 then 'Below 18'
when p.Age between 18 and 35 then '18-35'
when p.Age between 36 and 60 then '36-60'
else 'Above 60' end as age_group,count(a.AppointmentID)as total_appointments
from clean_patients p inner join clean_appointments a on p.PatientID=a.PatientID group by age_group order by total_appointments desc;
/*How many appointments are registered by each gender?*/
select p.Gender,count(a.AppointmentID) as total_appointments from clean_patients p
inner join clean_appointments a on p.PatientID=a.PatientID group by p.Gender
order by total_appointments desc;
SELECT *FROM clean_appointments WHERE PaymentMode IS NULL;
SELECT *FROM clean_appointments WHERE PaymentMode IS not NULL;
/*Find patients who:Belong to Hyderabad or Vijayawada.Are between 25 and 50 years old. Have names starting with 'A'. Display their details in descending order of age.*/
select PatientID,PatientName,Age,City from clean_patients where city in('Hyderabad','vijayawada') and Age between 25 and 50 and PatientName like 'A%'
order by Age desc;
/*Find the number of completed appointments for each doctor, but display only doctors who have completed more than 100 appointments.*/
select DoctorID,count(*) as completed_appointments
from clean_appointments where AppointmentStatus="Completed" group by DoctorID Having count(*)>100
order by completed_appointments desc;
/*Display all doctors, including doctors who don't have any appointments.*/
SELECT d.DoctorID,d.DoctorName,d.Department,
    COUNT(a.AppointmentID) AS Total_Appointments
FROM clean_appointments a
RIGHT JOIN clean_doctors d
    ON a.DoctorID = d.DoctorID
GROUP BY d.DoctorID,d.DoctorName,d.Department
ORDER BY Total_Appointments DESC;
/*Hospital management wants to analyse month-wise completed appointments and identify which month had the highest number of completed appointments.*/
SELECT
    DATE_FORMAT(
        STR_TO_DATE(AppointmentDate, '%Y-%m-%d'),'%Y-%m') AS Appointment_Month,
    COUNT(*) AS Completed_Appointments
FROM clean_appointments
WHERE AppointmentStatus = 'Completed'
  AND STR_TO_DATE(AppointmentDate, '%Y-%m-%d') IS NOT NULL
GROUP BY Appointment_Month ORDER BY Completed_Appointments DESC;
/*Hospital management wants to calculate the average treatment cost for each department. If any treatment cost is missing, consider it as zero. Display the average with 2 decimal places.*/
SELECT Department,ROUND(
        AVG(COALESCE(TreatmentCost, 0)),2) AS Average_Treatment_Cost
FROM clean_appointments
GROUP BY Department ORDER BY Average_Treatment_Cost DESC;
/*Display the next 10 appointments after skipping the first 10 records.*/
SELECT AppointmentID,PatientID,DoctorID,AppointmentStatus
FROM clean_appointments
ORDER BY AppointmentID
LIMIT 10 OFFSET 10;
/*Management frequently wants to see completed appointments.*/
CREATE VIEW Completed_Appointment_View AS
SELECT AppointmentID,PatientID,DoctorID,AppointmentStatus
FROM clean_appointments
WHERE AppointmentStatus = 'Completed';
SELECT *
FROM Completed_Appointment_View;
/*Hospital management wants to compare each patient's current appointment treatment cost with their previous appointment treatment cost.*/
SELECT
    PatientID,
    AppointmentID,
    AppointmentDate,
    TreatmentCost,
    LAG(TreatmentCost) OVER (
        PARTITION BY PatientID
        ORDER BY STR_TO_DATE(AppointmentDate, '%Y-%m-%d')
    ) AS Previous_Treatment_Cost
FROM clean_appointments;
/*Hospital management wants to identify the next appointment treatment cost for each patient to compare future and current treatment costs.*/
SELECT PatientID,
    AppointmentID,
    AppointmentDate,
    TreatmentCost,
    LEAD(TreatmentCost) OVER (
        PARTITION BY PatientID
        ORDER BY STR_TO_DATE(AppointmentDate, '%Y-%m-%d')
    ) AS Next_Treatment_Cost
FROM clean_appointments;

