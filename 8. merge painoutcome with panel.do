* 1. using painout come dta
use "painoutcome_all_waves.dta", clear
destring id, replace


save "pain_com_wave_fixed.dta", replace

* 2. merge pain outcome with panel
use "CHARLS_Painstudy_Mainpanel.dta", clear
merge 1:1 id wave using "painoutcome_all_waves.dta"

save "CHARLsubmission.dta", replace