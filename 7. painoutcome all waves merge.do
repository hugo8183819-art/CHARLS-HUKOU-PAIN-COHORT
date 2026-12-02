*==============================================================
* Step 1. Prepare each wave
* Standardize ID types and assign the correct survey year
*==============================================================

* Wave 1: 2011
use "painoutcome wave1.dta", clear

destring id, replace
recast double id

capture drop wave
gen float wave = 2011

save "painoutcome_wave1_ready.dta", replace


* Wave 2: 2013
use "painoutcome wave2.dta", clear

destring id, replace
recast double id

capture drop wave
gen float wave = 2013

save "painoutcome_wave2_ready.dta", replace


* Wave 3: 2015
use "painoutcome wave3.dta", clear

destring id, replace
recast double id

capture drop wave
gen float wave = 2015

save "painoutcome_wave3_ready.dta", replace


* Wave 4: 2018
use "painoutcome wave4.dta", clear

destring id, replace
recast double id

capture drop wave
gen float wave = 2018

save "painoutcome_wave4_ready.dta", replace


* Wave 5: 2020
use "painoutcome wave5.dta", clear

destring id, replace
recast double id

capture drop wave
gen float wave = 2020

save "painoutcome_wave5_ready.dta", replace


*==============================================================
* Step 2. Append the five prepared datasets
*==============================================================

use "painoutcome_wave1_ready.dta", clear

append using "painoutcome_wave2_ready.dta"
append using "painoutcome_wave3_ready.dta"
append using "painoutcome_wave4_ready.dta"
append using "painoutcome_wave5_ready.dta"


*==============================================================
* Step 3. Set formats and check the combined panel
*==============================================================

format id %15.0g
format wave %9.0g

label variable id "Individual ID"
label variable wave "Survey wave year"

duplicates report id wave
isid id wave

assert inlist(wave,2011,2013,2015,2018,2020)

sort id wave

describe id wave
tab wave, missing
count


*==============================================================
* Step 4. Save the combined pain dataset
*==============================================================

save "painoutcome_all_waves.dta", replace