**Forth wave pain

. use "D:\CHARLS\CHARLS 2018 Wave 4\Health_Status_and_Functioning.dta" 
(Health Status and Functioning of CHARLS 2018)


**wave

gen wave = 2018

**id
rename ID id

**prevalence

gen prevalence = .
replace prevalence = 0 if da041_w4 == 1 | da041_w4 == 2
replace prevalence = 1 if da041_w4 == 3 | da041_w4 == 4 | da041_w4 == 5
tab prevalence da041_w4


*** painstie rename
* 1. head
gen head = .
replace head = 0 if da042_s1 == 0
replace head = 1 if da042_s1 == 1
tab head

* 2. shoulder
gen shoulder = .
replace shoulder = 0 if da042_s2 == 0
replace shoulder = 1 if da042_s2 == 2
tab shoulder

* 3. arm
gen arm = .
replace arm = 0 if da042_s3 == 0
replace arm = 1 if da042_s3 == 3
tab arm

* 4. wrist
gen wrist = .
replace wrist = 0 if da042_s4 == 0
replace wrist = 1 if da042_s4 == 4
tab wrist

* 5. finger
gen finger = .
replace finger = 0 if da042_s5 == 0
replace finger = 1 if da042_s5 == 5
tab finger


* 6. chest
gen chest = .
replace chest = 0 if da042_s6 == 0
replace chest = 1 if da042_s6 == 6
tab chest

* 7. stomach
gen stomach = .
replace stomach = 0 if da042_s7 == 0
replace stomach = 1 if da042_s7 == 7
tab stomach

* 8. back
gen back = .
replace back = 0 if da042_s8 == 0
replace back = 1 if da042_s8 == 8
tab back


* 9. waist
gen waist = .
replace waist = 0 if da042_s9 == 0
replace waist = 1 if da042_s9 == 9
tab waist

* 10. buttock
gen buttock = .
replace buttock = 0 if da042_s10 == 0
replace buttock = 1 if da042_s10 == 10
tab buttock


* 11. leg
gen leg = .
replace leg = 0 if da042_s11 == 0
replace leg = 1 if da042_s11 == 11
tab leg


* 12. knee
gen knee = .
replace knee = 0 if da042_s12 == 0
replace knee = 1 if da042_s12 == 12
tab knee

* 13. ankle
gen ankle = .
replace ankle = 0 if da042_s13 == 0
replace ankle = 1 if da042_s13 == 13
tab ankle

* 14. toes
gen toes = .
replace toes = 0 if da042_s14 == 0
replace toes = 1 if da042_s14 == 14
tab toes

* 15. neck
gen neck = .
replace neck = 0 if da042_s15 == 0
replace neck = 1 if da042_s15 == 15
tab neck


***保留变量
keep id wave prevalence head shoulder arm wrist finger chest stomach back waist buttock leg knee ankle toes neck