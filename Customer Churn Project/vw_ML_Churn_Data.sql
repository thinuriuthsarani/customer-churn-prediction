--1. Inspect the Data

SELECT top 10 * FROM Telco_customer_churn;
SELECT COUNT (*) AS total_rows
FROM Telco_customer_churn;

--2. Handle the "Empty Space" Issue
UPDATE Telco_customer_churn
SET Total_Charges = NULL
WHERE Total_Charges = ' ' OR Total_Charges = '';

--3. Convert Text to Numbers (Type Casting)

-- 1. Handle the blank spaces in Total_Charges first
UPDATE Telco_customer_churn 
SET Total_Charges = NULL 
WHERE Total_Charges = ' ' OR Total_Charges = '';
GO
-- 2. Convert the Data Types
ALTER TABLE Telco_customer_churn ALTER COLUMN [Tenure_Months] INT;
ALTER TABLE Telco_customer_churn ALTER COLUMN [Monthly_Charges] FLOAT;
ALTER TABLE Telco_customer_churn ALTER COLUMN [Total_Charges] FLOAT;

-- 3. Verify the changes
SELECT COLUMN_NAME, DATA_TYPE 
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'Telco_customer_churn' 
AND COLUMN_NAME IN ('Tenure_Months', 'Monthly_Charges', 'Total_Charges');

--1. The "Contract" Killer
--(Statistically, Month-to-Month customers churn the most)

SELECT 
    Contract,
	COUNT(*) AS Customer_count,
	SUM (churn_value) AS churned_count,
	ROUND (AVG(CAST(Churn_Value AS FLOAT ))*100,2) AS Churn_Rate_Percentage
	FROM Telco_customer_churn
GROUP BY Contract
ORDER BY Churn_Rate_Percentage DESC;

--2. The "Technical Support" Factor
SELECT 
    Tech_Support, 
    COUNT(*) AS Total_Customers,
    ROUND(AVG(CAST(Churn_Value AS FLOAT)) * 100, 2) AS Churn_Rate
FROM Telco_customer_churn
GROUP BY Tech_Support;

--3. The "High Ticket" Risk
SELECT 
    Churn_Label, 
    ROUND(AVG(Monthly_Charges), 2) AS Avg_Monthly_Bill,
    ROUND(AVG(Tenure_Months), 2) AS Avg_Tenure_Months
FROM Telco_customer_churn
GROUP BY Churn_Label;

--Phase 4: Identify the "Churn Reasons"

SELECT TOP 5 
    Churn_Reason, 
    COUNT(*) AS Reason_Count
FROM Telco_customer_churn
WHERE Churn_Label = 'Yes'
GROUP BY Churn_Reason
ORDER BY Reason_Count DESC;

--Internet Service

SELECT 
    Internet_Service, 
    COUNT(*) AS Total_Customers,
    ROUND(AVG(CAST(Churn_Value AS FLOAT)) * 100, 2) AS Churn_Rate
FROM Telco_customer_churn
GROUP BY Internet_Service
ORDER BY Churn_Rate DESC;

--Month-to-month contract, Fiber Optic internet, and Tenure less than 6 months.

SELECT 
    CustomerID, 
    Contract, 
    Internet_Service, 
    Tenure_Months,
    CASE
	    WHEN Contract = 'Month-to-Month' 
             AND Internet_Service = 'Fiber Optic' 
             AND Tenure_Months < 6 THEN 'High Risk'
        WHEN Contract IN ('One Year', 'Two Year') THEN 'Low Risk'
        ELSE 'Medium Risk'
    END AS Risk_Profile
FROM Telco_customer_churn
WHERE Churn_Label = 'No';
-- Look at current customers to prevent them from leaving

--3. Final Project Conclusion
SELECT 
    Payment_Method, 
    ROUND(AVG(CAST(Churn_Value AS FLOAT)) * 100, 2) AS Churn_Rate
FROM Telco_customer_churn
GROUP BY Payment_Method
ORDER BY Churn_Rate DESC;

--Power BI

USE Telco;
GO

USE Telco;
GO

-- 1. Check if the view exists and delete it if it does
IF OBJECT_ID('vw_ChurnDataForBI', 'V') IS NOT NULL
    DROP VIEW vw_ChurnDataForBI;
GO

-- 2. Create the View with a NEW name
CREATE VIEW vw_ChurnDataForBI AS
SELECT 
    CustomerID,
    Gender,
    Tenure_Months,
    Contract,
    Internet_Service,
    Payment_Method,
    Monthly_Charges,
    Total_Charges,
    Churn_Label,
    Churn_Value,
    Churn_Reason,
    -- This helps Power BI calculate the Churn Rate easily
    CAST(Churn_Value AS FLOAT) AS Churn_Numeric,
    -- Your Risk Profile logic
    CASE 
        WHEN Contract = 'Month-to-Month' AND Internet_Service = 'Fiber Optic' AND Tenure_Months < 6 THEN 'High Risk'
        WHEN Contract IN ('One Year', 'Two Year') THEN 'Low Risk'
        ELSE 'Medium Risk'
    END AS Risk_Segment
FROM Telco_customer_churn;
GO

-- 3. Verify the view works
SELECT TOP 5 * FROM vw_ChurnDataForBI;

--##### New Codes Begins Here ####
--Prepare the ML View in SQL 

USE Telco;
GO

IF OBJECT_ID('vw_ML_Churn_Data', 'V') IS NOT NULL
    DROP VIEW vw_ML_Churn_Data;
GO

CREATE VIEW vw_ML_Churn_Data AS
SELECT
    CustomerID,
    Tenure_Months,
    Monthly_Charges,
    Total_Charges,
    -- 1. Force casting to VARCHAR to stop the "Bit vs Varchar" error
    CASE WHEN CAST(Gender AS VARCHAR(10)) = 'Female' THEN 1 ELSE 0 END AS Is_Female,
    
    -- 2. Check for 'Yes' or '1' safely
    CASE WHEN CAST(Senior_Citizen AS VARCHAR(10)) IN ('Yes', '1') THEN 1 ELSE 0 END AS Is_Senior,
    CASE WHEN CAST(Partner AS VARCHAR(10)) IN ('Yes', '1') THEN 1 ELSE 0 END AS Has_Partner,
    CASE WHEN CAST(Dependents AS VARCHAR(10)) IN ('Yes', '1') THEN 1 ELSE 0 END AS Has_Dependents,
    CASE WHEN CAST(Paperless_Billing AS VARCHAR(10)) IN ('Yes', '1') THEN 1 ELSE 0 END AS Is_Paperless,
    
    -- 3. Behavioral Features
    CASE WHEN CAST(Contract AS VARCHAR(50)) = 'Month-to-Month' THEN 1 ELSE 0 END AS Is_Monthly_Contract,
    CASE WHEN CAST(Tech_Support AS VARCHAR(50)) = 'Yes' THEN 1 ELSE 0 END AS Has_Tech_Support,
    CASE WHEN CAST(Internet_Service AS VARCHAR(50)) = 'Fiber Optic' THEN 1 ELSE 0 END AS Is_Fiber_User,
    CASE WHEN CAST(Online_Security AS VARCHAR(50)) = 'Yes' THEN 1 ELSE 0 END AS Has_Online_Security,
    
    -- 4. Target variable
    CAST(Churn_Value AS INT) AS Churn_Value
FROM Telco_customer_churn
WHERE Total_Charges IS NOT NULL;
GO

-- Final check to ensure all columns are numeric
SELECT TOP 5 * FROM vw_ML_Churn_Data;


