**Second wave pain

. use "D:\CHARLS\CHARLS 2013 Wave 2\Health_Status_and_Functioning.dta" 

**wave

gen wave = 2013

**id
rename ID id

**prevalence

gen prevalence = .
replace prevalence = 0 if wb16 == 1 | wb16 == 2
replace prevalence = 1 if wb16 == 3 | wb16 == 4 | wb16 == 5 
tab prevalence wb16


*** painstie rename

* 1. head
gen head = .
replace head = 0 if da042s1 == .
replace head = 1 if da042s1 == 1
tab head

* 2. shoulder
gen shoulder = .
replace shoulder = 0 if da042s2 == .
replace shoulder = 1 if da042s2 == 2
tab shoulder

* 3. arm
gen arm = .
replace arm = 0 if da042s3 == .
replace arm = 1 if da042s3 == 3
tab arm

* 4. wrist
gen wrist = .
replace wrist = 0 if da042s4 == .
replace wrist = 1 if da042s4 == 4
tab wrist

* 5. finger
gen finger = .
replace finger = 0 if da042s5 == .
replace finger = 1 if da042s5 == 5
tab finger


* 6. chest
gen chest = .
replace chest = 0 if da042s6 == .
replace chest = 1 if da042s6 == 6
tab chest

* 7. stomach
gen stomach = .
replace stomach = 0 if da042s7 == .
replace stomach = 1 if da042s7 == 7
tab stomach

* 8. back
gen back = .
replace back = 0 if da042s8 == .
replace back = 1 if da042s8 == 8
tab back


* 9. waist
gen waist = .
replace waist = 0 if da042s9 == .
replace waist = 1 if da042s9 == 9
tab waist

* 10. buttock
gen buttock = .
replace buttock = 0 if da042s10 == .
replace buttock = 1 if da042s10 == 10
tab buttock


* 11. leg
gen leg = .
replace leg = 0 if da042s11 == .
replace leg = 1 if da042s11 == 11
tab leg


* 12. knee
gen knee = .
replace knee = 0 if da042s12 == .
replace knee = 1 if da042s12 == 12
tab knee

* 13. ankle
gen ankle = .
replace ankle = 0 if da042s13 == .
replace ankle = 1 if da042s13 == 13
tab ankle

* 14. toes
gen toes = .
replace toes = 0 if da042s14 == .
replace toes = 1 if da042s14 == 14
tab toes

* 15. neck
gen neck = .
replace neck = 0 if da042s15 == .
replace neck = 1 if da042s15 == 15
tab neck


***save
keep id wave prevalence head shoulder arm wrist finger chest stomach back waist buttock leg knee ankle toes neck