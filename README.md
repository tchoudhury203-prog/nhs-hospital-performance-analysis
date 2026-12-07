<h1 align="center">🏥 NHS Hospital Performance Analysis</h1>

<h3 align="center">📊 Part 1: Waiting List Performance</h3>

<p align="center">
  Analysing NHS England Referral to Treatment (RTT) waiting list data using SQL, PostgreSQL and Power BI.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/SQL-PostgreSQL-336791?style=for-the-badge&logo=postgresql&logoColor=white">
  <img src="https://img.shields.io/badge/Visualisation-Power%20BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black">
  <img src="https://img.shields.io/badge/Documentation-GitHub-181717?style=for-the-badge&logo=github&logoColor=white">
</p>

---


# Table of Contents 📑

1. [Introduction](#1-introduction-)
2. [Background](#2-background-)
3. [Project Objectives](#3-project-objectives-)
4. [Tools and Technologies](#4-tools-and-technologies-)
5. [Dataset & Data Preparation](#5-dataset--data-preparation-)
6. [Analysis and Key Findings](#6-analysis-and-key-findings-)
7. [Power BI Dashboard](#7-power-bi-dashboard-)
8. [SQL Analysis](#8-sql-analysis-)
9. [Key Learnings](#9-key-learnings-)
10. [Conclusions](#10-conclusions-)
11. [Future Improvements](#11-future-improvements-)

</br>
</br>

# 1. Introduction 👋

This project explores NHS hospital waiting-list performance in England using publicly available data from NHS England. The analysis focuses on Referral to Treatment (RTT) waiting lists between March 2025 and March 2026, using SQL and Power BI to identify trends, compare performance and highlight areas of concern.

Using PostgreSQL, 13 monthly datasets were combined and analysed through 12 SQL queries covering national waiting-list trends, individual NHS trust performance and differences across medical specialties.

The findings were then presented through an interactive Power BI dashboard, allowing users to explore waiting-list performance through key indicators, historical trends and comparisons between providers and specialties.

The project demonstrates the use of SQL for data analysis and Power BI for transforming analytical findings into accessible visual insights.

</br>
</br>

# 2. Background 🎯


Referral to Treatment (RTT) waiting times measure the time patients wait from referral to consultant-led treatment within the NHS. The waiting-list data used in this project records incomplete pathways, representing patients who are still waiting for treatment at the end of each reporting month.

Waiting-list performance is an important indicator of pressure on NHS services. Large backlogs and extended waiting times can highlight areas where demand and treatment capacity may be under pressure.

This project examines three key waiting-time categories:

- **Within 18 weeks:** Patients whose waiting time is within the 18-week RTT standard.
- **19–51 weeks:** Patients who have exceeded 18 weeks but have not yet reached 52 weeks.
- **Over 52 weeks:** Patients who have been waiting for more than 52 weeks.

By examining these measures at national, trust and specialty level, the project aims to provide a broader understanding of waiting-list performance, identify differences between providers and highlight how performance has changed over time.

</br>
</br>

# 3. Project Objectives 🔍

The main objectibves of this project were to:

- Analyse national waiting-list trends over 13 months.
- Identify trusts with the largest waiting lists and poorest waiting-time performance.
- Compare waiting-list performance across medical specialties.
- Identify improvements and deteriorations between March 2025 and March 2026.
- Present findings through an interactive Power BI dashboard.

</br>
</br>

# 4. Tools and Technologies 🛠️

Below are the tools and technologies used in the making of this project:

| Tool | Purpose |
|---|---|
| PostgreSQL | Database management and SQL analysis |
| SQL | Data querying and analysis |
| Power BI | Interactive dashboard and visualisation |
| DAX | Measures and calculations |
| Power Query | Data transformation |
| GitHub | Version control and project documentation |

</br>
</br>

# 5. Dataset & Data Preparation 📂

### **5.1 - Data Source 🌐**

The data used in this project was obtained from [NHS England – Referral to Treatment (RTT) Waiting Times Statistics](https://www.england.nhs.uk/statistics/statistical-work-areas/rtt-waiting-times/).

The dataset provides monthly information on patients waiting for consultant-led treatment across NHS providers in England. It includes information on the size of waiting lists, waiting-time categories and the number of patients waiting beyond key time thresholds.

### **5.2- Dataset Overview**

The analysis uses 13 monthly datasets covering **March 2025 to March 2026**, inclusive. Each dataset was taken from the monthly NHS England RTT workbook, using the **Incomplete Provider** worksheet.

This worksheet contains waiting-list information at both provider and treatment-function level, allowing performance to be examined nationally, across individual NHS trusts and by medical specialty.

The data includes key measures such as:
- Total incomplete pathways (overall waiting-list size).
- Patients waiting within 18 weeks.
- Patients waiting over 52 weeks.
- Median and 92nd percentile waiting times.
- Waiting-time distribution across individual week-long intervals.

The 13 monthly datasets were combined to enable comparisons over time, rather than analysing each month independently.

### **5.3 - Data Cleaning 🧹**

Before importing the datasets into PostgreSQL, several preparation steps were carried out to ensure consistency and compatibility.

- **Missing and dash values:** Dash values in numerical fields were replaced with zero to allow the columns to be imported and stored as numeric data types.
- **Date formatting:** A `reporting_month` column was added to each monthly dataset to identify its reporting period. Dates were standardised using the `YYYY-MM-DD` format.
- **Percentage formatting:** Percentage values in the original Excel worksheets were stored as decimals. These were multiplied by 100 so they could be consistently represented as percentage values in the database.
- **Column consistency:** The monthly datasets were checked to ensure that their column structures and data types were consistent before being combined.

Following preparation, all 13 monthly datasets were imported into a single PostgreSQL table.

### **5.4 - Database Structure 🗄️**

The cleaned data was stored in a PostgreSQL table named `stg_waiting_list`, containing 120 columns.

The table includes provider and treatment-function identifiers, waiting-list measures, waiting-time distribution figures and the reporting month.

Key fields include:

| Column | Description |
|---|---|
| `provider_code` | Unique identifier for the NHS provider |
| `provider_name` | Name of the NHS provider |
| `treatment_function_code` | Identifier for the medical specialty or aggregate total |
| `treatment_function` | Name of the medical specialty or aggregate total |
| `total_incomplete_pathways` | Total number of patients waiting for treatment |
| `total_within_18_weeks` | Number of patients waiting within 18 weeks |
| `total_52_plus_weeks` | Number of patients waiting over 52 weeks |
| `pct_within_18_weeks` | Percentage of patients waiting within 18 weeks |
| `median_waiting_time_weeks` | Median waiting time in weeks |
| `percentile_92_waiting_time_weeks` | 92nd percentile waiting time in weeks |
| `reporting_month` | Reporting period for the dataset |

The table also contains 105 individual waiting-time band columns, providing a more detailed breakdown of patients by their waiting duration.

For national and trust-level analysis, the aggregate treatment-function code `C_999` was used to obtain overall provider totals. For specialty-level analysis, this aggregate row was excluded to avoid double-counting patients when examining individual treatment functions.

</br>
</br>

# 6. Analysis and Key Findings 📈

The analysis was divided into three areas to investigate NHS waiting-list performance at national, provider and specialty level. A total of 9 analytical questions were explored using SQL to identify national trends, compare individual NHS trusts and examine differences across medical specialties.

### **6.1 National Waiting List Trends**

This section examined changes in the overall NHS waiting list over the 13-month period from March 2025 to March 2026. Using aggregate functions, the analysis calculated monthly waiting-list totals, the number of patients waiting within 18 weeks and the number waiting over 52 weeks. The `C_999` treatment-function code was used to ensure that only overall provider totals were included, avoiding double-counting individual specialties.

**Key Findings**

- **Overall waiting list:** Decreased from 7,036,624 to 6,573,190 patients, a reduction of 463,434 (6.59%).
- **Patients waiting within 18 weeks:** Increased from 4,143,726 to 4,253,071, representing an increase of 109,345 (2.64%).
- **Patients waiting over 52 weeks:** Decreased from 176,738 to 90,173, a reduction of 86,565 (48.98%). The figure initially peaked at 193,581 in May 2025 before declining for the remainder of the period.
- **Within-18-week performance:** The proportion of patients waiting within 18 weeks increased from 58.89% to 64.70%, an improvement of 5.81 percentage points.

**Interpretation**

The findings indicate an overall improvement in national waiting-list performance over the reporting period. The reduction in the total waiting list, alongside the substantial decline in patients waiting over 52 weeks, suggests that the backlog reduced and waiting-time performance improved.

However, the national waiting list remained above 6.5 million patients in March 2026, demonstrating that significant waiting-list pressures remained despite these improvements. These findings describe changes over time and do not establish their underlying causes.

### **6.2 Trust-Level Performance**

This section compared individual NHS providers to identify differences in waiting-list size, waiting-time performance and changes over time. The analysis used March 2026 data for provider rankings and compared March 2025 with March 2026 to assess changes in performance.

The `C_999` treatment-function code was used to obtain overall provider totals. Four measures were examined: total waiting-list size, the percentage waiting over 18 weeks, the number waiting over 52 weeks and the percentage-point change in patients waiting within 18 weeks.

For the over-18-week comparison, a minimum waiting-list threshold of 10,000 pathways was applied to reduce the influence of very small denominators. Historical comparisons matched providers using their unique provider codes and included only trusts with data available in both reporting periods.

**Key Findings**

- **Largest waiting lists:** Mid and South Essex NHS Foundation Trust had the largest waiting list, with 173,933 patients, followed by Manchester University NHS Foundation Trust (165,568) and Royal Free London NHS Foundation Trust (133,309).
- **Highest proportion waiting over 18 weeks:** Mid and South Essex also ranked highest, with 49.40% of patients waiting beyond 18 weeks. University Hospitals Sussex and James Paget University Hospitals followed at 44.89% and 44.51%, respectively.
- **Largest 52+ week backlogs:** Mid and South Essex had the highest number of patients waiting over 52 weeks, at 12,148. Northern Care Alliance ranked second with 3,686, followed by University Hospitals Sussex with 3,580.
- **Greatest deterioration:** Sussex Community NHS Foundation Trust experienced the largest decline in within-18-week performance, falling from 72.82% to 55.53%, a deterioration of 17.29 percentage points.
- **Greatest improvement:** Shropshire Community Health NHS Trust recorded the largest improvement, increasing from 58.96% to 81.26%, a rise of 22.30 percentage points. University Hospitals Birmingham also recorded a substantial improvement of 18.45 percentage points.

**Interpretation**

The findings highlight considerable variation in waiting-list performance between NHS providers. Mid and South Essex NHS Foundation Trust stands out as a particular area of concern, ranking highest for overall waiting-list size, the proportion waiting beyond 18 weeks and the number waiting over 52 weeks.

However, waiting-list size alone does not provide a complete picture of provider performance. Manchester University NHS Foundation Trust had the second-largest waiting list but did not feature among the ten trusts with the highest number of patients waiting over 52 weeks. Similarly, University Hospitals Birmingham had a large waiting list but a relatively high proportion of patients waiting within 18 weeks.

The historical comparison also revealed substantial differences in how provider performance changed over the year, with some trusts recording considerable improvements while others experienced deterioration. This demonstrates the importance of assessing providers using multiple waiting-time measures rather than relying on a single indicator.

### **6.3 Specialty-Level Waiting List Analysis**

This section examined waiting-list performance across individual treatment functions, using March 2026 data for specialty rankings and comparing March 2025 with March 2026 to assess historical changes.

Records were grouped by treatment-function code and name, with the `C_999` aggregate total excluded to prevent double-counting. Waiting lists were examined using both absolute figures and percentages, covering patients waiting within 18 weeks, 19–51 weeks and over 52 weeks.

The analysis ranked the ten specialties with the largest waiting lists, the highest proportion waiting over 18 weeks and the greatest number waiting over 52 weeks. Historical comparisons used percentage-point changes in within-18-week performance for treatment functions with non-zero waiting-list totals in both reporting periods.

**Key Findings**

- **Largest waiting lists:** Trauma and Orthopaedics had the largest waiting list, with 675,454 patients, followed by Other – Medical Services (595,961) and ENT (547,977).
- **Highest proportion waiting over 18 weeks:** Oral Surgery had the highest proportion, with 44.71% of patients waiting beyond 18 weeks. Plastic Surgery followed at 43.65%, while Trauma and Orthopaedics recorded 42.22%.
- **Largest 52+ week backlogs:** Trauma and Orthopaedics had the highest number of patients waiting over 52 weeks, at 15,491, followed by ENT (12,325) and Gynaecology (9,736).
- **Greatest historical improvement:** Respiratory Medicine recorded the largest improvement in within-18-week performance, increasing from 64.11% to 74.98%, a rise of 10.87 percentage points.
- **Improvements across treatment functions:** All 23 treatment functions included in the historical comparison recorded an improvement in their proportion of patients waiting within 18 weeks.

**Interpretation**

The analysis highlights considerable differences in waiting-list volumes and waiting-time performance across medical specialties. Trauma and Orthopaedics, ENT and Gynaecology consistently featured among the specialties with the largest waiting lists and highest numbers of patients waiting over 52 weeks, indicating that they account for substantial volumes of long-waiting patients.

However, percentage-based comparisons reveal a different perspective. Oral Surgery and Plastic Surgery had particularly high proportions of patients waiting beyond 18 weeks, despite having smaller overall waiting lists than the largest specialties. This demonstrates why absolute figures and percentages should be considered together when assessing performance.

The historical comparison provides a more encouraging picture, with all 23 treatment functions included in the analysis recording an improvement in within-18-week performance. Respiratory Medicine experienced the largest increase, at 10.87 percentage points.

### **Overall Analysis Summary**

Across the three areas of analysis, the findings indicate an improvement in NHS waiting-list performance between March 2025 and March 2026. The national waiting list decreased, the number of patients waiting over 52 weeks fell substantially, and the proportion waiting within 18 weeks increased.

Despite this progress, the analysis identified considerable variation between individual trusts and medical specialties. Mid and South Essex NHS Foundation Trust had particularly high waiting-list pressures, while Oral Surgery and Plastic Surgery recorded some of the poorest specialty-level waiting-time proportions.

Overall, the project demonstrates the importance of examining waiting-list performance from multiple perspectives. Combining absolute waiting-list volumes, percentage-based measures and historical comparisons provides a more rounded understanding than relying on any single performance indicator.

</br>
</br>

# 7. Power BI Dashboard 📊

### **7.1 Dashboard Overview**

An interactive Power BI dashboard was developed to present the findings of the SQL analysis in a clear and accessible format. The report allows users to explore NHS waiting-list performance across national trends, individual NHS trusts and medical specialties between March 2025 and March 2026.

The dashboard is organised into four main pages:

- **National Overview:** Provides a summary of the latest waiting-list position, including key performance indicators, national waiting-list figures and the distribution of patients across waiting-time categories.
- **National Trends:** Examines how the national waiting list has changed over the 13-month reporting period, highlighting trends in overall waiting-list size, patients waiting within 18 weeks and patients waiting over 52 weeks.
- **Trust Performance:** Compares individual NHS providers by waiting-list size, the proportion of patients waiting over 18 weeks, long-waiting backlogs and changes in performance over time.
- **Specialty Analysis:** Examines differences between medical specialties, identifying those with the largest waiting lists, highest proportions waiting beyond 18 weeks and greatest numbers waiting over 52 weeks.

The report was built using Power BI, with Power Query used for data preparation and DAX measures developed to calculate key performance indicators and percentage-based metrics. A date dimension and separate provider and specialty dimensions were also created to support filtering and analysis.

Interactive features allow users to explore the data through filters and slicers, while navigation buttons provide access to the different report pages. A dedicated information page outlines the data sources, definitions and methodology used throughout the analysis.

### **7.2 National Overview**

![National Overview Dashboard](images/national_overview.png)

### **7.3 National Trends**

![National Trends Dashboard](images/national_trends.png)

### **7.4 Trust Performance**

![Trust Performance Dashboard](images/trust_performance.png)

### **7.5 Specialty Analysis**

![Specialty Analysis Dashboard](images/specialty_analysis.png)

### **7.6 Methodology**

![Specialty Analysis Dashboard](images/methodology.png)

You can find the Dashboard here:

[Download the Power BI Dashboard (.pbix)](dashboard/1_nhs_hospital_waiting_times.pbix)


</br>
</br>

# 8. SQL Analysis 💻

PostgreSQL was used to query and analyse the combined NHS waiting-list dataset. A total of 9 analytical queries were developed across three areas: national waiting-list trends, trust-level performance and specialty-level analysis.

The queries were designed to aggregate waiting-list figures, compare performance across reporting periods and identify differences between providers and medical specialties.

### **8.1 SQL Techniques Used**

The project involved several SQL techniques, including:

- **Aggregate functions:** Used `SUM()` to calculate waiting-list totals and patient counts across providers, specialties and reporting months.
- **GROUP BY and ORDER BY:** Grouped records by reporting month, provider and treatment function, and ranked results to identify the largest waiting lists and areas of concern.
- **CASE WHEN:** Applied conditional aggregation to compare waiting-list figures between March 2025 and March 2026 within a single query.
- **Common Table Expressions (CTEs):** Used CTEs to organise more complex queries, particularly historical performance comparisons.
- **Calculated metrics:** Developed percentage-based measures and percentage-point changes to compare waiting-time performance.
- **Filtering and NULL handling:** Used `WHERE`, `HAVING` and `NULLIF()` to filter relevant records, exclude aggregate rows where necessary and prevent division-by-zero errors.

### **8.2 SQL Queries & Results**

The complete SQL script and individual query results are available below.

- [View Complete SQL Analysis Script](nhs_analysis.sql)

</br>

- [1 - National Waiting List Trends](query_results/1_waiting_list_trend_results.csv)

- [2.1 - Trust Waiting List Size](query_results/2.1_trust_level_performance_results.csv)
- [2.2 - Trust Waiting Time Performance](query_results/2.2_trust_level_performance_results.csv)
- [2.3 - Trust 52+ Week Backlogs](query_results/2.3_trust_level_performance_results.csv)
- [2.4 - Trust Historical Performance](query_results/2.4_trust_level_performance_results.csv)

- [3.1 - Specialty Waiting List Size](query_results/3.1_specialty_level_analysis_results.csv)
- [3.2 - Specialty Waiting Time Performance](query_results/3.2_specialty_level_analysis_results.csv)
- [3.3 - Specialty 52+ Week Backlogs](query_results/3.3_specialty_level_analysis_results.csv)
- [3.4 - Specialty Historical Performance](query_results/3.4_specialty_level_analysis_results.csv)


The query results are provided as CSV files, allowing the outputs of the analysis to be explored separately from the SQL script.

</br>
</br>

# 9. Key Learnings 🧠

Working on this project provided practical experience in taking raw data through the stages of data preparation, SQL analysis and visualisation. It also helped develop my understanding of NHS waiting-list data and the importance of selecting appropriate measures when comparing performance.

### **9.1 Technical Skills**

- **SQL and PostgreSQL:** Improved my ability to write SQL queries using joins aggregate functions, conditional logic, CTEs and calculated metrics to analyse larger datasets.
- **Data preparation:** Gained experience combining multiple monthly datasets, handling missing values, standardising data types and preparing data for analysis.
- **Power BI and DAX:** Developed an interactive dashboard using DAX measures, calculated metrics, filters and slicers to present analytical findings.
- **Data modelling:** Gained practical experience creating a relational data model using fact and dimension tables, with relationships to support filtering across different reporting dimensions.
- **Data visualisation:** Improved my ability to select appropriate visualisations and present trends, comparisons and key performance indicators in an accessible format.

### **9.2 Analytical Skills**

- **Trend analysis:** Developed an understanding of how to compare performance over time and identify patterns, fluctuations and longer-term changes.
- **Comparative analysis:** Learned to assess performance across different NHS trusts and medical specialties using consistent measures.
- **Metric selection:** Recognised the importance of using both absolute figures and percentages, as larger waiting lists do not necessarily indicate poorer waiting-time performance.
- **Data interpretation:** Improved my ability to translate query results into meaningful findings, identify areas of concern and draw evidence-based conclusions.
- **Data communication:** Gained experience presenting findings through an interactive dashboard, supported by written explanations and visualisations.

Overall, the project strengthened my ability to work through the full data analysis process, from preparing raw datasets and writing SQL queries to interpreting results and communicating insights through Power BI.

</br>
</br>

# 10. Conclusions 📝

This project analysed NHS referral-to-treatment waiting-list performance across England between March 2025 and March 2026, using PostgreSQL for data analysis and Power BI to present the findings.

The analysis identified an overall improvement in national waiting-list performance, with the total backlog decreasing and the number of patients waiting over 52 weeks falling by almost 49%. However, significant waiting-list pressures remained, with more than 6.5 million incomplete pathways recorded in March 2026.

Comparisons between NHS trusts and medical specialties also highlighted considerable differences in performance. Mid and South Essex NHS Foundation Trust had particularly high waiting-list pressures, while specialties such as Oral Surgery and Plastic Surgery had relatively high proportions of patients waiting beyond 18 weeks. These findings demonstrate the importance of considering multiple performance measures when assessing waiting lists.

From a technical perspective, the project provided practical experience in preparing and analysing multiple datasets using SQL, developing a relational data model and building an interactive Power BI dashboard. It also strengthened my ability to interpret analytical results and communicate findings through visualisations.

Overall, the project demonstrates how SQL and Power BI can be used together to transform publicly available healthcare data into meaningful insights, providing a clearer understanding of waiting-list trends and differences in NHS provider performance.

</br>
</br>

# 11. Future Improvements 🚀

The current project focuses on NHS referral-to-treatment waiting-list performance. However, waiting-list figures alone do not provide a complete picture of hospital performance. Further analysis could incorporate additional NHS datasets to explore hospital activity and service pressures.

Potential extensions include:

- **Hospital Activity Analysis:** Incorporate NHS England data on completed admitted and non-admitted RTT pathways to examine treatment activity, compare activity levels across providers and explore how completed pathways relate to changes in waiting-list backlogs.
- **A&E Performance Analysis:** Introduce Accident and Emergency (A&E) statistics to investigate attendance volumes, emergency admissions and performance against the four-hour waiting-time standard.
- **Combined Performance Analysis:** Bring waiting-list, hospital activity and A&E data together to provide a broader view of NHS hospital performance and explore relationships between waiting-list pressures and hospital activity.

These extensions would build on the existing SQL and Power BI framework, expanding the project beyond waiting-list analysis towards a more comprehensive assessment of NHS hospital performance.
