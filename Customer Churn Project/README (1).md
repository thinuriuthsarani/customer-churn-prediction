# Customer Churn Prediction Project

## 📌 Project Title
Telecom Customer Churn Analysis and Prediction Using SQL and Machine Learning

---

## 🎯 Problem Statement

Customer churn is a major challenge for telecom companies. When customers stop using the service, the company loses revenue.

The goal of this project is to analyze customer data, identify factors affecting churn, and build machine learning models to predict customers who are likely to leave.

---

## 🎯 Objectives

- Clean and prepare data using SQL
- Perform exploratory data analysis
- Build machine learning models for churn prediction
- Identify high-risk customers
- Export prediction results for business use

---

## 🛠 Tools & Technologies Used

- SQL Server
- Python
- Pandas
- Scikit-learn
- Matplotlib
- Seaborn
- PyODBC

---

## 📊 Methodology

### 1️⃣ Data Preparation (SQL)

- Handled missing values
- Converted data types
- Created a machine learning view (`vw_ML_Churn_Data`)
- Transformed categorical variables into numerical features

### 2️⃣ Data Analysis

- Analyzed churn distribution
- Examined relationships between churn and:
  - Contract type
  - Tenure
  - Monthly charges
  - Internet service
  - Technical support

### 3️⃣ Machine Learning Models

- Logistic Regression
- Random Forest

The models were trained using an 80/20 train-test split.

### 4️⃣ Customer Risk Segmentation

Customers were classified into:

- High Risk (≥ 0.7)
- Medium Risk (0.4 – 0.7)
- Low Risk (< 0.4)

High-risk customers were exported to CSV for business action.

---

## 📈 Results

- Identified key factors influencing churn
- Built predictive models
- Generated churn probability for each customer
- Created risk-based customer segmentation

---

## 📁 Output Files

- Churn_Predictions.csv
- High_Risk_Customers.csv

---

## 🚀 Learning Outcomes

- SQL data processing
- Feature engineering
- Machine learning model building
- Model evaluation
- Business-oriented data analysis

---

## 👩‍💻 Author

Thinuri Uthsarani
