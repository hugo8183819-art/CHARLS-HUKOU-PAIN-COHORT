*==============================================================
* panelcleaning_v2.do
* Build a 2011-2020 individual-wave panel (16 variables) from the
* Harmonized CHARLS file and the raw CHARLS wave modules.
*
* Inputs : D:/charls/Harmonized CHARLS/.../H_CHARLS_D_Data.dta
*          CHARLS 2011 demographic_background.dta (bc002)
*          CHARLS 2011 health_care_and_insurance.dta (ea001s1-ea001s10)
*          CHARLS 2013/2015/2018/2020 demographic and health modules
*          (individual IDs only)
* Output : D:/charls/CHARLS_Painstudy_Mainpanel.dta
*
* Pain-related variables are neither read nor processed here.
*==============================================================

clear all
set more off
capture log close build_log
log using "D:/charls/harmonized15_from_source/logs/panelcleaning_v2.log", replace text name(build_log)

*==============================================================
* Stage 1. 2011 baseline cohort, hukou and insurance supplements,
*          baseline covariates
*==============================================================

* 1.1 Load the Harmonized file and keep the 2011 baseline cohort
*     (inw1==1), one record per person.
use "D:/charls/Harmonized CHARLS/Harmonized CHARLS 普通波次/H_CHARLS_D_Data.dta", clear
count
keep if inw1==1
count
keep ID ID_w1 rabyear ragender raeduc_c r1mstath r1hukou h1rural hh1ctot hh1itot r1hibpe r1diabe r1arthre r1dyslipe

* The 12-digit harmonized ID is unique and of fixed length; the string
* key preserves leading zeros.
duplicates report ID
isid ID
assert length(ID)==12

* The 11-digit raw ID (ID_w1) is unique and maps one-to-one onto the
* 12-digit ID: first 10 characters identical, character 11 equal to 0,
* last character identical.
duplicates report ID_w1
isid ID_w1
assert !missing(ID_w1)
assert substr(ID,1,10)==substr(ID_w1,1,10)
assert substr(ID,11,1)=="0"
assert substr(ID,12,1)==substr(ID_w1,11,1)

rename ID idstr
rename ID_w1 ID
save "D:/charls/harmonized15_from_source/data/01a_baseline_raw.dta", replace

* 1.2 Check person-key uniqueness in the two 2011 supplement files
*     before merging.
use "D:/charls/CHARLS 2011 Wave 1/demographic_background.dta", clear
keep ID
count
duplicates report ID
isid ID

use "D:/charls/CHARLS 2011 Wave 1/health_care_and_insurance.dta", clear
keep ID ea001s1 ea001s2 ea001s3 ea001s4 ea001s5 ea001s6 ea001s7 ea001s8 ea001s9 ea001s10
count
duplicates report ID
isid ID

* 1.3 Add the 2011 hukou follow-up item (bc002 only); all baseline
*     members are kept.
use "D:/charls/harmonized15_from_source/data/01a_baseline_raw.dta", clear
merge 1:1 ID using "D:/charls/CHARLS 2011 Wave 1/demographic_background.dta", keep(master match) keepusing(bc002) gen(_merge)
tab _merge, missing
assert _merge==1 | _merge==3
drop _merge

* 1.4 Add the 2011 health insurance items (ea001s1-ea001s10);
*     unmatched baseline members are kept.
merge 1:1 ID using "D:/charls/CHARLS 2011 Wave 1/health_care_and_insurance.dta", keep(master match) keepusing(ea001s1 ea001s2 ea001s3 ea001s4 ea001s5 ea001s6 ea001s7 ea001s8 ea001s9 ea001s10) gen(_merge)
tab _merge, missing
assert _merge==1 | _merge==3
drop _merge
count

* 1.5 Baseline variables, one block per variable.

* id: 12-digit string ID converted to double, one-to-one.
gen double id = real(idstr)
label variable id "Individual ID (12 digits)"

* birth: harmonized year of birth, missing values kept.
gen float birth = rabyear
label variable birth "Year of birth"

* gender: ragender 1 (man) -> 1; 2 (woman) -> 0; other values missing.
gen float gender = .
replace gender = 1 if ragender==1
replace gender = 0 if ragender==2
label define gender_lbl 0 "Female" 1 "Male"
label values gender gender_lbl
label variable gender "Gender"

* education: raeduc_c 1 -> 0; 2/3 -> 1; 4 -> 2; 5 -> 3; 6-10 -> 4;
*            all other values missing.
gen float education = .
replace education = 0 if raeduc_c==1
replace education = 1 if raeduc_c==2 | raeduc_c==3
replace education = 2 if raeduc_c==4
replace education = 3 if raeduc_c==5
replace education = 4 if raeduc_c==6 | raeduc_c==7 | raeduc_c==8 | raeduc_c==9 | raeduc_c==10
label define edu5 0 "Illiterate" 1 "Literate below primary" 2 "Primary school" 3 "Middle school" 4 "High school and above"
label values education edu5
label variable education "Education"

* marital: r1mstath 1/2 -> 1 (married, spouse may be absent);
*          4/5/7/8 -> 0 (separated, divorced, widowed, never married);
*          other values missing.
gen float marital = .
replace marital = 1 if r1mstath==1 | r1mstath==2
replace marital = 0 if r1mstath==4 | r1mstath==5 | r1mstath==7 | r1mstath==8
label define mstat2 0 "Separated/divorced/widowed/never married" 1 "Married (incl. spouse absent)"
label values marital mstat2
label variable marital "Marital status"

* hukou: agricultural hukou -> 0 (rural), non-agricultural hukou -> 1
*        (urban); unified residence hukou is split by bc002.
gen float hukou = .
replace hukou = 0 if r1hukou==1
replace hukou = 1 if r1hukou==2
replace hukou = 0 if r1hukou==3 & bc002==1
replace hukou = 1 if r1hukou==3 & bc002==2
label define hukou_lbl 0 "Rural" 1 "Urban"
label values hukou hukou_lbl
label variable hukou "Hukou status"

* insurance: any valid 2011 insurance option -> 1 (insured); no valid
*            option but ea001s10==10 -> 0 (uninsured); else missing.
*            A valid option takes precedence over "no insurance".
gen float insurance = .
replace insurance = 1 if ea001s1==1 | ea001s2==2 | ea001s3==3 | ea001s4==4 | ea001s5==5 | ea001s6==6 | ea001s7==7 | ea001s8==8 | ea001s9==9
replace insurance = 0 if missing(insurance) & ea001s10==10
label define insur2 0 "No insurance" 1 "Insured"
label values insurance insur2
label variable insurance "Health insurance"

* residency: h1rural 0 = urban community, 1 = rural village; recoded
*            to 0 = rural, 1 = urban (same direction as hukou).
gen float residency = .
replace residency = 1 if h1rural==0
replace residency = 0 if h1rural==1
label define resid_lbl 0 "Rural" 1 "Urban"
label values residency resid_lbl
label variable residency "Place of residence"

* Household annual consumption and income: taken directly from the
* source; not re-aggregated, not rescaled, not winsorized, not imputed.
gen double hh_consumption_2011 = hh1ctot
label variable hh_consumption_2011 "Household annual consumption 2011"
gen double hh_income_2011 = hh1itot
label variable hh_income_2011 "Household annual income 2011"

* Four chronic conditions: 0 = no, 1 = yes, any other value (including
* all missing codes) = 2 Missing.
label define dis3 0 "No" 1 "Yes" 2 "Missing"

gen float hypertension_pre_2011 = .
replace hypertension_pre_2011 = 0 if r1hibpe==0
replace hypertension_pre_2011 = 1 if r1hibpe==1
replace hypertension_pre_2011 = 2 if missing(r1hibpe)
label values hypertension_pre_2011 dis3
label variable hypertension_pre_2011 "Hypertension before 2011"

gen float diabetes_pre_2011 = .
replace diabetes_pre_2011 = 0 if r1diabe==0
replace diabetes_pre_2011 = 1 if r1diabe==1
replace diabetes_pre_2011 = 2 if missing(r1diabe)
label values diabetes_pre_2011 dis3
label variable diabetes_pre_2011 "Diabetes before 2011"

gen float arthritis_pre_2011 = .
replace arthritis_pre_2011 = 0 if r1arthre==0
replace arthritis_pre_2011 = 1 if r1arthre==1
replace arthritis_pre_2011 = 2 if missing(r1arthre)
label values arthritis_pre_2011 dis3
label variable arthritis_pre_2011 "Arthritis before 2011"

gen float dyslipidemia_pre_2011 = .
replace dyslipidemia_pre_2011 = 0 if r1dyslipe==0
replace dyslipidemia_pre_2011 = 1 if r1dyslipe==1
replace dyslipidemia_pre_2011 = 2 if missing(r1dyslipe)
label values dyslipidemia_pre_2011 dis3
label variable dyslipidemia_pre_2011 "Dyslipidemia before 2011"

* 1.6 Baseline distributions and key uniqueness.
tab gender, missing
tab education, missing
tab marital, missing
tab hukou, missing
tab insurance, missing
tab residency, missing
tab hypertension_pre_2011, missing
tab diabetes_pre_2011, missing
tab arthritis_pre_2011, missing
tab dyslipidemia_pre_2011, missing
sum birth hh_consumption_2011 hh_income_2011, detail
duplicates report idstr
isid idstr
duplicates report id
isid id

* 1.7 Save the baseline covariates.
keep idstr id birth gender education marital hukou insurance residency arthritis_pre_2011 hypertension_pre_2011 dyslipidemia_pre_2011 diabetes_pre_2011 hh_consumption_2011 hh_income_2011
order idstr id birth gender education marital hukou insurance residency arthritis_pre_2011 hypertension_pre_2011 dyslipidemia_pre_2011 diabetes_pre_2011 hh_consumption_2011 hh_income_2011
format id %15.0g
format birth %9.0g
format gender %9.0g
format education %29.0g
format marital %23.0g
format hukou %9.0g
format insurance %9.0g
format residency %9.0g
format arthritis_pre_2011 %9.0g
format hypertension_pre_2011 %9.0g
format dyslipidemia_pre_2011 %9.0g
format diabetes_pre_2011 %9.0g
format hh_consumption_2011 %15.2f
format hh_income_2011 %15.2f
count
save "D:/charls/harmonized15_from_source/data/01_baseline_covariates.dta", replace

*==============================================================
* Stage 2. Wave-specific individual records, appended
*==============================================================

* 2.1 2011: one record per baseline member.
use "D:/charls/harmonized15_from_source/data/01_baseline_covariates.dta", clear
keep idstr
gen float wave = 2011
count
duplicates report idstr wave
isid idstr wave
save "D:/charls/harmonized15_from_source/data/02_records_2011.dta", replace

* 2.2 2013: union of demographic and health module IDs, then
*     intersected with the baseline cohort.
use "D:/charls/CHARLS 2013 Wave 2/Demographic_Background.dta", clear
keep ID
count
duplicates report ID
isid ID
merge 1:1 ID using "D:/charls/CHARLS 2013 Wave 2/Health_Status_and_Functioning.dta", keep(master match using) keepusing(ID) gen(_merge)
tab _merge, missing
assert _merge==1 | _merge==2 | _merge==3
drop _merge
count
rename ID idstr
merge m:1 idstr using "D:/charls/harmonized15_from_source/data/01_baseline_covariates.dta", keep(match) keepusing(idstr) gen(_merge)
tab _merge, missing
assert _merge==3
drop _merge
gen float wave = 2013
keep idstr wave
count
duplicates report idstr wave
isid idstr wave
save "D:/charls/harmonized15_from_source/data/02_records_2013.dta", replace

* 2.3 2015: union of demographic and health module IDs, then
*     intersected with the baseline cohort.
use "D:/charls/CHARLS 2015 Wave 3/Demographic_Background.dta", clear
keep ID
count
duplicates report ID
isid ID
merge 1:1 ID using "D:/charls/CHARLS 2015 Wave 3/Health_Status_and_Functioning.dta", keep(master match using) keepusing(ID) gen(_merge)
tab _merge, missing
assert _merge==1 | _merge==2 | _merge==3
drop _merge
count
rename ID idstr
merge m:1 idstr using "D:/charls/harmonized15_from_source/data/01_baseline_covariates.dta", keep(match) keepusing(idstr) gen(_merge)
tab _merge, missing
assert _merge==3
drop _merge
gen float wave = 2015
keep idstr wave
count
duplicates report idstr wave
isid idstr wave
save "D:/charls/harmonized15_from_source/data/02_records_2015.dta", replace

* 2.4 2018: union of demographic and health module IDs, then
*     intersected with the baseline cohort.
use "D:/charls/CHARLS 2018 Wave 4/Demographic_Background.dta", clear
keep ID
count
duplicates report ID
isid ID
merge 1:1 ID using "D:/charls/CHARLS 2018 Wave 4/Health_Status_and_Functioning.dta", keep(master match using) keepusing(ID) gen(_merge)
tab _merge, missing
assert _merge==1 | _merge==2 | _merge==3
drop _merge
count
rename ID idstr
merge m:1 idstr using "D:/charls/harmonized15_from_source/data/01_baseline_covariates.dta", keep(match) keepusing(idstr) gen(_merge)
tab _merge, missing
assert _merge==3
drop _merge
gen float wave = 2018
keep idstr wave
count
duplicates report idstr wave
isid idstr wave
save "D:/charls/harmonized15_from_source/data/02_records_2018.dta", replace

* 2.5 2020: union of demographic and health module IDs, then
*     intersected with the baseline cohort.
use "D:/charls/CHARLS 2020 Wave 5/Demographic_Background.dta", clear
keep ID
count
duplicates report ID
isid ID
merge 1:1 ID using "D:/charls/CHARLS 2020 Wave 5/Health_Status_and_Functioning.dta", keep(master match using) keepusing(ID) gen(_merge)
tab _merge, missing
assert _merge==1 | _merge==2 | _merge==3
drop _merge
count
rename ID idstr
merge m:1 idstr using "D:/charls/harmonized15_from_source/data/01_baseline_covariates.dta", keep(match) keepusing(idstr) gen(_merge)
tab _merge, missing
assert _merge==3
drop _merge
gen float wave = 2020
keep idstr wave
count
duplicates report idstr wave
isid idstr wave
save "D:/charls/harmonized15_from_source/data/02_records_2020.dta", replace

* 2.6 Append 2011-2020.
use "D:/charls/harmonized15_from_source/data/02_records_2011.dta", clear
append using "D:/charls/harmonized15_from_source/data/02_records_2013.dta"
append using "D:/charls/harmonized15_from_source/data/02_records_2015.dta"
append using "D:/charls/harmonized15_from_source/data/02_records_2018.dta"
append using "D:/charls/harmonized15_from_source/data/02_records_2020.dta"
count
duplicates report idstr wave
isid idstr wave
tab wave
save "D:/charls/harmonized15_from_source/data/03_panel_ids.dta", replace

*==============================================================
* Stage 3. Attach baseline covariates, compute age, write the
*          16-variable panel
*==============================================================

* 3.1 Attach the time-invariant baseline covariates.
use "D:/charls/harmonized15_from_source/data/03_panel_ids.dta", clear
merge m:1 idstr using "D:/charls/harmonized15_from_source/data/01_baseline_covariates.dta", keepusing(id birth gender education marital hukou insurance residency arthritis_pre_2011 hypertension_pre_2011 dyslipidemia_pre_2011 diabetes_pre_2011 hh_consumption_2011 hh_income_2011) gen(_merge)
tab _merge, missing
assert _merge==3
drop _merge

* 3.2 Age: nominal wave year minus harmonized year of birth.
gen float age = wave - birth
label variable age "Age"

* 3.3 Variable order, storage types and display formats.
order id wave birth age gender education marital hukou insurance residency arthritis_pre_2011 hypertension_pre_2011 dyslipidemia_pre_2011 diabetes_pre_2011 hh_consumption_2011 hh_income_2011
keep id wave birth age gender education marital hukou insurance residency arthritis_pre_2011 hypertension_pre_2011 dyslipidemia_pre_2011 diabetes_pre_2011 hh_consumption_2011 hh_income_2011
format id %15.0g
format wave %9.0g
format birth %9.0g
format age %9.0g
format gender %9.0g
format education %29.0g
format marital %23.0g
format hukou %9.0g
format insurance %9.0g
format residency %9.0g
format arthritis_pre_2011 %9.0g
format hypertension_pre_2011 %9.0g
format dyslipidemia_pre_2011 %9.0g
format diabetes_pre_2011 %9.0g
format hh_consumption_2011 %15.2f
format hh_income_2011 %15.2f
label variable wave "Survey wave year"

* 3.4 Panel structure checks.
count
sort id wave
duplicates report id wave
isid id wave
tab wave
bysort id: gen byte first_id = (_n==1)
count if first_id==1
drop first_id

* 3.5 Main variable distributions.
tab gender, missing
tab education, missing
tab marital, missing
tab hukou, missing
tab insurance, missing
tab residency, missing
tab arthritis_pre_2011, missing
tab hypertension_pre_2011, missing
tab dyslipidemia_pre_2011, missing
tab diabetes_pre_2011, missing
sum birth age hh_consumption_2011 hh_income_2011

* 3.6 Requested 2011 checks.
tab gender if wave==2011, missing
tab insurance if wave==2011, missing
tab hukou if wave==2011, missing
tab residency if wave==2011, missing

* 3.7 Final variable names, storage types and formats.
describe id wave birth age gender education marital hukou insurance residency arthritis_pre_2011 hypertension_pre_2011 dyslipidemia_pre_2011 diabetes_pre_2011 hh_consumption_2011 hh_income_2011

save "D:/charls/CHARLS_Painstudy_Mainpanel", replace
log close build_log
