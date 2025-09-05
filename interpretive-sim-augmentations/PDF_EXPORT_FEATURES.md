# PDF Export and User Name Features

## Overview

The HRIS Analytics Suite now includes comprehensive PDF export functionality and user name tracking to facilitate assignment verification and professional reporting. All reports include proper academic references to ensure academic integrity and professional standards. **NEW: Separate PDF exports are now available for each analysis type within the Human Capital ROI module.**

## User Name Input

### Location
- **Input Field:** Located in the "Overview Dashboard" tab
- **Default Value:** "Boudreaux Thibodaux"
- **Purpose:** Student identification for assignment verification

### Features
- **Persistent Storage:** Name is maintained throughout the session
- **Default Fallback:** If left empty, defaults to "Boudreaux Thibodaux"
- **Report Integration:** Automatically included in all exported PDF reports

## PDF Export Functionality

### Available Reports

#### 1. Human Capital ROI Module Reports (NEW: Separate Reports)
The Human Capital ROI module now provides **three separate PDF export buttons** for individual analysis types:

##### A. Turnover Cost Analysis Report
- **Location:** Turnover Cost Calculator tab within HC ROI module
- **Button:** "Export Turnover Report (PDF)"
- **Content:**
  - Comprehensive turnover cost analysis
  - Four main cost categories breakdown
  - Detailed cost calculations and methodology
  - Strategic recommendations for cost reduction
  - **Academic References:** Cascio et al. (2019)

##### B. Absenteeism Cost Analysis Report
- **Location:** Absenteeism Cost Calculator tab within HC ROI module
- **Button:** "Export Absenteeism Report (PDF)"
- **Content:**
  - 12-step absenteeism costing methodology
  - Detailed calculation breakdown
  - Cost components analysis
  - Prevention and management strategies
  - **Academic References:** Cascio et al. (2019)

##### C. Human Capital ROI Analysis Report
- **Location:** Human Capital ROI tab within HC ROI module
- **Button:** "Export HC ROI Report (PDF)"
- **Content:**
  - Four key HC ROI metrics (HCRF, HCCF, HCVA, HCROI)
  - Metric definitions and formulas
  - Analysis insights and interpretations
  - Strategic recommendations
  - **Academic References:** Fitz-enz (2009) and Cascio et al. (2019)

#### 2. HRIS Simulator Report
- **Location:** HRIS Simulator tab
- **Button:** "Export HRIS Report (PDF)"
- **Content:**
  - Overview of simulated HRIS data
  - Employee demographics and compensation analysis
  - Performance metrics and insights
  - Simulation parameters and recommendations
  - **Academic References:** Cascio et al. (2019) and Fitz-enz (2009)

#### 3. Budget Analysis Report
- **Location:** Budget Analysis tab
- **Button:** "Export Budget Report (PDF)"
- **Content:**
  - HR budget allocation analysis
  - Priority-action alignment assessment
  - Strategic recommendations
  - Resource optimization suggestions
  - **Academic References:** Cascio et al. (2019) and Fitz-enz (2009)

#### 4. Financial Statements Report
- **Location:** Financial Statements tab
- **Button:** "Export Financial Report (PDF)"
- **Content:**
  - Comprehensive financial analysis
  - Income statement, balance sheet, and cash flow analysis
  - HR integration metrics
  - Strategic implications and recommendations
  - **Academic References:** Fitz-enz (2009) and Cascio et al. (2019)

### Report Features

#### Professional Formatting
- **Table of Contents:** Automatic generation with section numbering
- **Header Information:** Title, author (student name), and date
- **Section Organization:** Logical flow with clear headings
- **Professional Layout:** Clean, academic-style formatting

#### Academic Integrity
- **Proper Citations:** APA format references included in all reports
- **Source Attribution:** Clear identification of methodology sources
- **Academic Standards:** Professional academic writing style
- **Reference Section:** Dedicated references section in each report

#### Student Verification
- **Name Inclusion:** Student name prominently displayed in all reports
- **Date Stamping:** Current date automatically included
- **Filename Convention:** `Analysis_Type_StudentName_YYYYMMDD.pdf`
- **Assignment Tracking:** Easy identification for grading
- **Module Integration:** Student name passed to all module-specific exports

#### Content Quality
- **Executive Summary:** High-level overview for each report
- **Detailed Analysis:** Comprehensive explanations of metrics and findings
- **Recommendations:** Actionable insights and suggestions
- **Academic Standards:** Professional language and structure

## Academic References

### Primary Sources

#### Fitz-enz, J. (2009)
- **Title:** *The ROI of Human Capital: Measuring the Economic Value of Employee Performance* (2nd Edition)
- **Publisher:** American Management Association
- **Usage:** Human Capital ROI calculations and metrics

#### Cascio, W. F., Boudreau, J. W., & Fink, A. (2019)
- **Title:** *Investing in People: Financial Impact of Human Resource Initiatives* (3rd ed.)
- **Publisher:** Society for Human Resource Management
- **Usage:** Absenteeism and turnover costing methodologies

### Reference Integration
- **In-Text Citations:** Properly formatted throughout reports
- **Reference Section:** Complete bibliographic information
- **Methodology Attribution:** Clear identification of calculation sources
- **Academic Standards:** APA format compliance

## Technical Implementation

### Dependencies
```r
library(rmarkdown)
library(knitr)
library(lubridate)
```

### File Generation Process
1. **Template Creation:** Dynamic R Markdown content generation
2. **Reference Integration:** Academic citations and bibliography
3. **Temporary Files:** Secure temporary file handling
4. **PDF Rendering:** Professional PDF output with LaTeX
5. **Cleanup:** Automatic temporary file removal

### Error Handling
- **Graceful Failures:** Proper error handling for PDF generation
- **User Feedback:** Clear notifications for success/failure
- **Fallback Options:** Default values when inputs are missing

## Usage Instructions

### For Students
1. **Enter Name:** Go to Overview Dashboard and enter your name
2. **Navigate to Module:** Use the sidebar menu to go to the Human Capital ROI module
3. **Choose Analysis Type:** Select the specific tab (Turnover, Absenteeism, or HC ROI)
4. **Perform Analysis:** Complete your calculations and analysis
5. **Export Specific Report:** Click the green export button for that analysis type
6. **Submit Assignments:** Use generated PDFs for assignment submission
7. **Academic Integrity:** Reports include proper citations and references

### For Instructors
1. **Verify Completion:** Check student names in exported reports
2. **Review Analysis:** Assess quality of calculations and insights
3. **Track Submissions:** Use date stamps to verify timely completion
4. **Grade Assignments:** Professional format facilitates easy grading
5. **Academic Standards:** Verify proper citation and reference usage
6. **Separate Assessment:** Grade each analysis type independently

## File Naming Convention

### Format
`Analysis_Type_StudentName_YYYYMMDD.pdf`

### Examples
- `Turnover_Cost_Analysis_Boudreaux Thibodaux_20250626.pdf`
- `Absenteeism_Cost_Analysis_Boudreaux Thibodaux_20250626.pdf`
- `Human_Capital_ROI_Analysis_Boudreaux Thibodaux_20250626.pdf`
- `HRIS_Simulator_Report_John Doe_20250626.pdf`
- `Budget_Analysis_Report_Jane Smith_20250626.pdf`
- `Financial_Statements_Report_Student Name_20250626.pdf`

## Benefits

### For Students
- **Focused Reports:** Separate reports for each analysis type
- **Professional Output:** High-quality reports suitable for submission
- **Easy Verification:** Clear identification for assignment tracking
- **Comprehensive Documentation:** Complete analysis summaries
- **Academic Standards:** Professional formatting and content
- **Proper Citations:** Academic integrity with proper references
- **Flexible Submission:** Submit individual analysis reports as needed

### For Instructors
- **Individual Assessment:** Grade each analysis type separately
- **Assignment Tracking:** Easy identification of student work
- **Quality Assessment:** Professional reports facilitate grading
- **Verification:** Date stamps and names ensure authenticity
- **Consistency:** Standardized format across all submissions
- **Academic Integrity:** Proper citations and references included
- **Flexible Grading:** Assess specific competencies independently

### For Learning
- **Documentation Skills:** Students learn to create professional reports
- **Analysis Summary:** Forces students to synthesize their findings
- **Presentation Skills:** Professional output preparation
- **Academic Integrity:** Clear attribution and verification
- **Research Skills:** Exposure to academic citation standards
- **Modular Learning:** Focus on specific analysis types
- **Skill Development:** Practice with different methodologies

## Troubleshooting

### Common Issues
1. **PDF Generation Fails:** Check LaTeX installation
2. **Name Not Appearing:** Ensure name is entered in Overview tab
3. **File Not Downloading:** Check browser download settings
4. **Formatting Issues:** Verify rmarkdown package installation
5. **References Missing:** Ensure all required packages are installed
6. **Wrong Report Type:** Verify you're in the correct tab before exporting

### Solutions
1. **Install LaTeX:** Required for PDF generation
2. **Clear Browser Cache:** May resolve download issues
3. **Check Permissions:** Ensure write access to download directory
4. **Update Packages:** Keep rmarkdown and knitr current
5. **Verify Citations:** Check that reference formatting is correct
6. **Tab Navigation:** Ensure you're in the correct analysis tab

## Future Enhancements

### Potential Improvements
- **Custom Templates:** Allow instructors to customize report templates
- **Data Integration:** Include actual calculation results in reports
- **Interactive Elements:** Add charts and graphs to PDFs
- **Batch Export:** Export all reports simultaneously
- **Email Integration:** Direct email submission functionality
- **Additional References:** Include more academic sources as needed
- **Student Name Integration:** Include student name in module-specific reports

### Scalability
- **Multiple Formats:** Support for Word, HTML, and other formats
- **Template Library:** Pre-built templates for different assignment types
- **Institutional Branding:** Custom headers and footers
- **Advanced Analytics:** Integration with learning management systems
- **Citation Management:** Integration with reference management tools
- **Individual Assessment:** Enhanced grading rubrics for each analysis type 