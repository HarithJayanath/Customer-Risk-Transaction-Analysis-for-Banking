SELECT * 
FROM loanpredictiondataset;

-- Removing duplicates

CREATE TABLE loanpredictiondataset_staging
LIKE loanpredictiondataset;

INSERT loanpredictiondataset_staging
SELECT *
FROM loanpredictiondataset;

SELECT COUNT(*) AS total_rows,
COUNT(DISTINCT Loan_ID) AS unique_ids
FROM loanpredictiondataset_staging;

SELECT *, ROW_NUMBER() 
OVER(PARTITION BY Gender,Married,Dependents,Education,Self_Employed,ApplicantIncome,CoapplicantIncome,LoanAmount,Loan_Amount_Term,Credit_History,Property_Area)
AS row_num
FROM loanpredictiondataset_staging;

CREATE TABLE `loanpredictiondataset_staging2` (
  `Loan_ID` text,
  `Gender` text,
  `Married` text,
  `Dependents` int DEFAULT NULL,
  `Education` text,
  `Self_Employed` text,
  `ApplicantIncome` int DEFAULT NULL,
  `CoapplicantIncome` int DEFAULT NULL,
  `LoanAmount` int DEFAULT NULL,
  `Loan_Amount_Term` int DEFAULT NULL,
  `Credit_History` text,
  `Property_Area` text,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO loanpredictiondataset_staging2
SELECT *, ROW_NUMBER() 
OVER(PARTITION BY Gender,Married,Dependents,Education,Self_Employed,ApplicantIncome,CoapplicantIncome,LoanAmount,Loan_Amount_Term,Credit_History,Property_Area) AS row_num
FROM loanpredictiondataset_staging;

SELECT *
FROM loanpredictiondataset_staging2
WHERE row_num > 1 ;

SET SQL_SAFE_UPDATES = 0;

DELETE 
FROM loanpredictiondataset_staging2
WHERE row_num > 1 ;

ALTER TABLE loanpredictiondataset_staging2
DROP COLUMN row_num;

-- Removing null/empty rows

CREATE TABLE loanpredictiondataset_staging3
LIKE loanpredictiondataset_staging2;

INSERT loanpredictiondataset_staging3
SELECT *
FROM loanpredictiondataset_staging2;

SELECT *
FROM loanpredictiondataset_staging3;

SET SQL_SAFE_UPDATES = 0;

DELETE FROM loanpredictiondataset_staging3
WHERE 
    Gender IS NULL OR Gender = '' OR
    Married IS NULL OR Married = '' OR
    Dependents IS NULL OR Dependents = '' OR
    Education IS NULL OR Education = '' OR
    Self_Employed IS NULL OR Self_Employed = '' OR
    ApplicantIncome IS NULL OR ApplicantIncome = '' OR
    CoapplicantIncome IS NULL OR CoapplicantIncome = '' OR
    LoanAmount IS NULL OR LoanAmount = '' OR
    Loan_Amount_Term IS NULL OR Loan_Amount_Term = '' OR
    Credit_History IS NULL OR Credit_History = '' OR
    Property_Area IS NULL OR Property_Area = '';
