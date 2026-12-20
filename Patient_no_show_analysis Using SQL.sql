-- Datacleaning

select * from healthcare_analytics.med_app
limit 20;
 
 Alter table healthcare_analytics.med_app
       Change column Hipertension Hypertension int,
	   Change column Handcap Disability_count int,
       Change column `No-show` No_show varchar (3);
       
Alter Table healthcare_analytics.med_app
	   Add column ScheduledDay_F Datetime,
       Add column AppointmentDay_F Date;

Update healthcare_analytics.med_app
set ScheduledDay_F = str_to_date(Replace(Replace(ScheduledDay, 'T',''),'Z',''), '%Y-%m-%d %H:%i:%s'),
AppointmentDay_F = str_to_date(Replace(Replace(AppointmentDay, 'T',''),'Z',''), '%Y-%m-%d %H:%i:%s');

Alter Table healthcare_analytics.med_app
	  Drop Column ScheduledDay,
	  Drop Column AppointmentDay;

Alter Table healthcare_analytics.med_app
      Change Column ScheduledDay_F ScheduledDay Datetime,
      Change Column AppointmentDay_F AppointmentDay Datetime;

select * from healthcare_analytics.med_app
limit 20;

Select
	Min(Age),
    Max(Age)
From healthcare_analytics.med_app;

Delete From healthcare_analytics.med_app
     Where Age = -1;

Alter Table healthcare_analytics.med_app
     Add Column Lead_Time_Days int;

Update  healthcare_analytics.med_app
     Set Lead_Time_Days = datediff(AppointmentDay, Date(ScheduledDay));
     
Select MIN(Lead_Time_Days),
       Max(Lead_Time_Days)
From healthcare_analytics.med_app;

Select * From healthcare_analytics.med_app
       where Lead_Time_Days < 0;
       
Delete From healthcare_analytics.med_app
       where Lead_Time_Days < 0;
       
       
-- Data Exploration

Select 
No_show,
Count(*) As Total_Appointments,
Round(Count(*) * 100.0/ (select count(*) from healthcare_analytics.med_app),2) as T_PCT
From healthcare_analytics.med_app
Group by No_show;

-- Relevance of day of the week 

Select 
    Dayname(AppointmentDay)as appointment_day,
    Count(*) as total_appointments,
    Sum(Case when No_show = 'Yes' Then 1 Else 0 End) as no_shows,
    Round(Sum(Case when No_show = 'Yes' Then 1 Else 0 End) * 100 / Count(*), 2) as no_show_rate
From healthcare_analytics.med_app
Group by Dayname (AppointmentDay)
Order by no_show_rate Desc;

-- Relevance of lead time

Select 
Case 
	When Lead_Time_Days = 0 Then 'Same Day'
    When Lead_Time_Days Between 1 and 3 Then 'Short (1-3 Days)'
    When Lead_Time_Days Between 4 and 7 Then 'Within a week'
    Else 'Long Lead (8+ Days)'
End as Lead_time_Stamp,
Count(*) As Total_Appointments_LT,
Round(Sum(Case when No_show = 'Yes' Then 1 Else 0 End) * 100 / Count(*), 2) as no_show_rate_LT
From healthcare_analytics.med_app
Group by Lead_time_Stamp
Order by no_show_rate_LT Desc;

-- Age group

Select 
	 Case 
		When Age between 0 and 12 Then 'Child'
        When Age between 13 and 19 Then 'Teen'
        When Age between 20 and 30 Then 'Young Adult'
        When Age between 40 and 59 Then 'Adult'
        Else 'Senior'
End as Age_group,
Count(*) as Total_appointments_AGE,
Round(Sum(Case when No_show = 'Yes' Then 1 Else 0 End) * 100 / Count(*), 2) as no_show_rate_AGE
From healthcare_analytics.med_app
Group by Age_group
Order by no_show_rate_AGE Desc;

-- SMS reminders help

Select 
	 Case When sms_received = 1 Then 'Recieved SMS' Else 'No SMS'
End as SMS_Status,
Count(*) as Total_appointments_SMS,
Round(Sum(Case when No_show = 'Yes' Then 1 Else 0 End) * 100 / Count(*), 2) as no_show_rate_SMS
From healthcare_analytics.med_app 
Group by SMS_Status;

-- Risk Rank (Neighbourhood)

Select 
		Neighbourhood,
        Count(*) as Total_appointments_RISK,
Round(Sum(Case when No_show = 'Yes' Then 1 Else 0 End) * 100 / Count(*), 2) as no_show_rate_RISK,
Rank() over (order by Round(Sum(Case when No_show = 'Yes' Then 1 Else 0 End) * 100 / Count(*), 2) DESC) as Risk_rank
From healthcare_analytics.med_app 
Group by Neighbourhood
Having Count(*) >= 100
Order by no_show_rate_RISK Desc
limit 15;

-- Risk Score (Patient)

Select 
		Patientid,
        appointmentid,
        appointmentday,
        no_show,
        Count(*) over (
        partition by PatientID
        Order by AppointmentDay
        Rows Between Unbounded preceding and 1 preceding) as prior_appointments,
        Sum(Case when No_show = 'Yes' Then 1 Else 0 End) Over
        (partition by PatientID
        Order by AppointmentDay
        Rows Between Unbounded preceding and 1 preceding) as prior_no_shows
From healthcare_analytics.med_app
Order by patientid, appointmentday;

--

Create view V_appointment_risk as 
with patient_history as (
	Select 
		PatientId,
        AppointmentID,
        AppointmentDay,
        Neighbourhood,
        lead_time_days,
        sms_received,
        scholarship,
        No_show,
        Count (*) over (
        Partition by patientId
        order by AppointmentDay
        Rows Between Unbounded preceding and 1 preceding) as prior_appointments,
        Sum(Case when No_show = 'Yes' Then 1 Else 0 End) Over
        (partition by PatientID
        Order by AppointmentDay
        Rows Between Unbounded preceding and 1 preceding) as prior_no_shows
        From healthcare_analytics.med_app
        )
