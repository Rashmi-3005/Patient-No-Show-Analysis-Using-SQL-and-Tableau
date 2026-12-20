# Patient-No-Show-Analysis-Using-SQL-and-Tableau

 <p align="center"><h1 align="center">Patient No-Show Analysis Using SQL & Tableau</h1></p> <!-- Optional: add a banner/icon here, e.g. <p align="center"><img src="images/banner.png" width="150"></p> -->

Business Problem:

Missed appointments waste clinical capacity, lengthen waiting times for other patients and cost healthcare providers revenue. This project looks at 110,521 appointments from 62,298 patients across 81 neighbourhoods to find which patients, booking patterns and locations are linked to a higher risk of no-shows. The goal is to help clinics identify high-risk appointments, focus reminder and follow-up resources, and prevent avoidable no-shows.

Data & Tools:
- Dataset: Medical Appointment No Shows (public Kaggle dataset), 110,521 appointments between 29 Apr 2016 and 8 Jun 2016 after cleaning
- Database: MySQL Workbench
- Visualization: Tableau (8 worksheets combined into 2 dashboards)
- Techniques Used: CTEs, Window Functions (RANK, COUNT/SUM OVER with custom frames), CASE-based bucketing, conditional aggregation, and views

Approach/Methodology:
- Cleaning: Renamed misspelled or unclear columns (Hipertension, Handcap, No-show), converted ISO text timestamps into proper DATETIME/DATE fields, removed records with an invalid age (-1), created a Lead_Time_Days field, and removed records where the appointment date was before the scheduling date.
Exploratory analysis: Established the baseline no-show rate (20.2%), then compared it by day of week, lead time, age group, SMS reminder status and neighbourhood (minimum 100 appointments).
- Advanced analysis: Used window functions to count each patient's prior appointments and prior no-shows (excluding the current row to avoid data leakage), built a V_appointment_risk view with a prior no-show rate, and assigned each appointment a risk tier (High, Medium, Low, or New Patient - Monitor).
- Dashboard: Exported the cleaned and risk-scored data to CSV and built Tableau worksheets for total appointments, no-show rate, average lead time, day of week, lead-time buckets, top 10 neighbourhoods, risk tier breakdown and a high-risk patient filter.
- Findings: Summarized the results into four key findings that connect back to the main business problem.

Key Findings:
- Lead time is the strongest driver of no-shows. Same-day bookings are missed only 4.65% of the time, compared with 32.06% for bookings made 8 or more days ahead (about 7x higher). Day of week matters little (19.4% to 21.2%).
- SMS reminders work, but the raw numbers hide it. Patients with an SMS show a higher overall no-show rate (27.57% vs 16.70%) only because SMS is sent for longer-lead bookings. Within the same lead-time group, SMS lowers no-shows by about 2 to 7 percentage points (for 8+ days: 29.41% vs 36.05%).
- Some groups and places are higher risk. Teens (25.95%) and young adults (24.63%) miss the most, and seniors (15.31%) the least. Santos Dumont (28.9%), Santa Cecilia (27.5%) and Itarare (26.3%) are the top-ranked neighbourhoods, and Itarare also has high volume (3,514 appointments).
- Patient history separates high-risk from low-risk appointments. High Risk appointments are missed 31.28% of the time versus 8.71% for Low Risk (about 3.6x). However, 56% of appointments (62,298) are from first-time patients with no history, so lead time and demographics must cover them.

Key SQL Techniques Used:
- ALTER TABLE, UPDATE, DELETE and STR_TO_DATE / DATEDIFF to clean and standardize data
- CTEs to stage patient history before building the risk view
- Window functions: RANK() OVER (ORDER BY ...) to rank neighbourhoods, and COUNT() / SUM() OVER (PARTITION BY PatientID ORDER BY AppointmentDay ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) for prior appointments and prior no-shows
- CASE-based bucketing to convert lead time and age into business-readable categories
- Conditional aggregation (SUM(CASE WHEN No_show = 'Yes' ...)) to calculate no-show rates
- HAVING to filter out neighbourhoods with too few appointments
- Views (CREATE VIEW) to create a reusable risk dataset for Tableau
