xtset id wave

**gen cohort variable***
gen cohort_hist = .
replace cohort_hist = 1 if birth < 1945
replace cohort_hist = 2 if birth >= 1945 & birth < 1955
replace cohort_hist = 3 if birth >= 1955 & birth < 1965
replace cohort_hist = 4 if birth >= 1965

xtset id wave

**recode binary hukou in my way (hukou1)***
recode hukou (0=1 "Rural") (1=0 "Urban"), gen(hukou1)


**gen trinary hukou variable (hukou2)**
gen hukou2 = .
replace hukou2 = 1 if hukou == 1
replace hukou2 = 2 if hukou == 0 & residency == 1
replace hukou2 = 3 if hukou == 0 & residency == 0
label define hukou2_lbl 1 "Urban" 2 "Rural-In-Urban" 3 "Rural-in-Rural"
label values hukou2 hukou2_lbl
tab hukou2

**gen household comsumption quartile variable (pche_quartile)***

xtile pche_quartile = hh_consumption_2011, nq(4)
replace pche_quartile = 5 if missing(hh_consumption_2011)
label define pche_q_label ///
    1 "1st quartile" ///
    2 "2nd quartile" ///
    3 "3rd quartile" ///
    4 "4th quartile" ///
    5 "Missing", replace
label values pche_quartile pche_q_label
label variable pche_quartile "Household consumption quartiles"
tab pche_quartile, missing



* Run the full model to identify the analytical sample
xtgee prevalence i.pche_quartile i.arthritis_pre_2011 ///
    i.hypertension_pre_2011 i.dyslipidemia_pre_2011 ///
    i.diabetes_pre_2011 i.education i.hukou1##i.wave ///
    i.marital i.gender i.cohort_hist, ///
    family(binomial) link(logit) corr(exchangeable) ///
    eform vce(robust)

* Identify the estimation sample
gen byte analytical_sample = e(sample)
keep if analytical_sample == 1
count
egen byte person_tag = tag(id)
count if person_tag == 1
tab wave	
	
	
	



*==============================================================
* Descriptive statistics
*==============================================================

* Number of unique individuals in the analytical sample
count if person_tag==1
tab hukou1 if person_tag==1, missing
tab hukou2 if person_tag==1, missing
* Binary hukou classification
tab hukou1 education if person_tag==1, row col missing
tab hukou1 pche_quartile if person_tag==1, row col missing
tab hukou1 marital if person_tag==1, row missing
tab hukou1 gender if person_tag==1, row missing
tab hukou1 arthritis_pre_2011 if person_tag==1, row col missing
tab hukou1 hypertension_pre_2011 if person_tag==1, row col missing
tab hukou1 dyslipidemia_pre_2011 if person_tag==1, row missing
tab hukou1 diabetes_pre_2011 if person_tag==1, row missing
tab hukou1 cohort_hist if person_tag==1, row missing
* Wave-specific pain prevalence
by wave, sort: tab hukou1 prevalence, row

* Three-category hukou and residency classification
tab hukou2 pche_quartile if person_tag==1, row col missing
tab hukou2 education if person_tag==1, row col missing
tab hukou2 gender if person_tag==1, row missing
tab hukou2 marital if person_tag==1, row missing
tab hukou2 arthritis_pre_2011 if person_tag==1, row col missing
tab hukou2 hypertension_pre_2011 if person_tag==1, row col missing
tab hukou2 dyslipidemia_pre_2011 if person_tag==1, row missing
tab hukou2 diabetes_pre_2011 if person_tag==1, row missing 
tab hukou2 cohort_hist if person_tag==1, row missing
* Wave-specific pain prevalence
by wave, sort: tab hukou2 prevalence, row



***binary Hukou full model
xtgee prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education i.hukou1##i.wave i.marital ///
      i.gender i.cohort_hist, family(binomial) link(logit) corr(exchangeable) eform vce(robust)
//binary Hukou  (Predicted Probabilities) */
margins hukou1#wave
/* figure for presentation*/
marginsplot, xdimension(wave) ///
    title("Aggregate Level of Urban-Rural Pain Disparities") ///
    xtitle("Years After Baseline Survey") ytitle("Pain Prevalance") ///
    xlabel(2011 "2011" 2013 "2013" 2015 "2015" 2018 "2018" 2020 "2020") ///
    legend(order(1 "Urban Hukou" 2 "Rural Hukou") title("Hukou Status")) 
** table n0
est sto n0  	  
esttab n0, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")	
	  	
	
	
**binary Hukou born before 1945
xtgee prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education i.hukou1##i.wave i.marital ///
      i.gender if cohort_hist == 1, family(binomial) link(logit) corr(exchangeable) eform vce(robust)
//Before 1945 binary Hukou  (Predicted Probabilities) /
margins hukou1#wave
/* figure for presentation */
marginsplot, xdimension(wave) ///
    title("Individuals Born Before 1945") ///
    xtitle("Years After Baseline Survey") ytitle("Pain Prevalance") ///
    xlabel(2011 "2011" 2013 "2013" 2015 "2015" 2018 "2018" 2020 "2020") ///
    legend(order(1 "Urban Hukou" 2 "Rural Hukou") title("Hukou Status")) 		
	
** table n1
est sto n1  	  
esttab n1, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")	
	
	
	
	  
**binary Hukou born between 1945-1954
xtgee prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education i.hukou1##i.wave i.marital ///
      i.gender if cohort_hist == 2, family(binomial) link(logit) corr(exchangeable) eform vce(robust)
//1945-1954 Predicted Probabilities */
margins hukou1#wave
/* figure */
marginsplot, xdimension(wave) ///
    title("Individuals Born Between 1945-1954") ///
    xtitle("Years After Baseline Survey") ytitle("Pain Prevalance") ///
    xlabel(2011 "2011" 2013 "2013" 2015 "2015" 2018 "2018" 2020 "2020") ///
    legend(order(1 "Urban Hukou" 2 "Rural Hukou") title("Hukou Status")) 	
** table n2
est sto n2  	  
esttab n2, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")	
	
	
	
**binary Hukou born between 1955-1964
xtgee prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education i.hukou1##i.wave i.marital ///
      i.gender if cohort_hist == 3, family(binomial) link(logit) corr(exchangeable) eform vce(robust)
//1955-1964 binary hukou (Predicted Probabilities) */
margins hukou1#wave
/* figure */
marginsplot, xdimension(wave) ///
    title("Individuals Born Between 1955-1964") ///
    xtitle("Years After Baseline Survey") ytitle("Pain Prevalance") ///
    xlabel(2011 "2011" 2013 "2013" 2015 "2015" 2018 "2018" 2020 "2020") ///
    legend(order(1 "Urban Hukou" 2 "Rural Hukou") title("Hukou Status")) 	
** table n3
est sto n3  	  
esttab n3, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")	
	
	
	
**binary hukou born after 1965
xtgee prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education i.hukou1##i.wave i.marital ///
      i.gender if cohort_hist == 4, family(binomial) link(logit) corr(exchangeable) eform vce(robust)
//After 1965 Predicted Probabilities */
margins hukou1#wave
/* figure */
marginsplot, xdimension(wave) ///
    title("Individuals Born After 1965") ///
    xtitle("Years After Baseline Survey") ytitle("Pain Prevalance") ///
    xlabel(2011 "2011" 2013 "2013" 2015 "2015" 2018 "2018" 2020 "2020") ///
    legend(order(1 "Urban Hukou" 2 "Rural Hukou") title("Hukou Status")) 		
** table n4
est sto n4  	  
esttab n4, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")		

***hukou and cohort interaction robust check*****
xtgee prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education i.hukou1##i.cohort_hist i.wave i.marital ///
      i.gender, family(binomial) link(logit) corr(exchangeable) eform vce(robust)
** table m2
est sto m2  	  
esttab m2, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")	
	  		
	
	
***trinary Hukou full sample***
xtgee prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education ib3.hukou2##i.wave i.marital ///
      i.gender i.cohort_hist, family(binomial) link(logit) corr(exchangeable) eform vce(robust)
//trinary hukou (Predicted Probabilities) */
margins hukou2#wave
/* figure */
marginsplot, xdimension(wave) ///
    title("Aggregate Level of Urban-Rural Pain Disparities") ///
    xtitle("Age of Individual (2011–2020)") ytitle("Pain Prevalance") ///
    xlabel(2011 "2011" 2013 "2013" 2015 "2015" 2018 "2018" 2020 "2020") ///
    legend(order(1 "Urban Hukou" 2 "Rural Hukou in Urban" 3 "Rural Hukou in Rural") title("Hukou Status")) 	
** table n5
est sto n5  	  
esttab n5, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")	
	
	
	
	
**trinary hukou born before 1945**
xtgee prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education ib3.hukou2##i.wave i.marital ///
      i.gender if cohort_hist == 1, family(binomial) link(logit) corr(exchangeable) eform vce(robust)
//trinary hukou (Predicted Probabilities) */
margins hukou2#wave
/* figure */
marginsplot, xdimension(wave) ///
    title("Individuals Born Before 1945") ///
    xtitle("Age of Individual (2011–2020)") ytitle("Pain Prevalance") ///
    xlabel(2011 "71" 2013 "73" 2015 "75" 2018 "78" 2020 "80") ///
    legend(order(1 "Urban Hukou" 2 "Rural Hukou in Urban" 3 "Rural Hukou in Rural") title("Hukou Status")) 	
** table n6
est sto n6  	  
esttab n6, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")	
	
	
	
**trinary hukou born before 1945-1954**
xtgee prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education ib3.hukou2##i.wave i.marital ///
      i.gender if cohort_hist == 2, family(binomial) link(logit) corr(exchangeable) eform vce(robust)
//trinary hukou (Predicted Probabilities) */
margins hukou2#wave
/*figure */
marginsplot, xdimension(wave) ///
    title("Individuals Born Between 1945-1954") ///
    xtitle("Age of Individual (2011–2020)") ytitle("Pain Prevalance") ///
    xlabel(2011 "61" 2013 "63" 2015 "65" 2018 "68" 2020 "70") ///
    legend(order(1 "Urban Hukou" 2 "Rural Hukou in Urban" 3 "Rural Hukou in Rural") title("Hukou Status")) 	
** table n7
est sto n7  	  
esttab n7, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")	
	
	
**trinary hukou born 1955-1964***
xtgee prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education ib3.hukou2##i.wave i.marital ///
      i.gender if cohort_hist == 3, family(binomial) link(logit) corr(exchangeable) eform vce(robust)
//trinary hukou (Predicted Probabilities)  */
margins hukou2#wave
/* figure */
marginsplot, xdimension(wave) ///
    title("Individuals Born Between 1955-1964") ///
    xtitle("Age of Individual (2011–2020)") ytitle("Pain Prevalance") ///
    xlabel(2011 "51" 2013 "53" 2015 "55" 2018 "58" 2020 "60") ///
    legend(order(1 "Urban Hukou" 2 "Rural Hukou in Urban" 3 "Rural Hukou in Rural") title("Hukou Status")) 		
** table n8
est sto n8  	  
esttab n8, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")		

**trinary hukou born after 1965
xtgee prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education ib3.hukou2##i.wave i.marital ///
      i.gender if cohort_hist == 4, family(binomial) link(logit) corr(exchangeable) eform vce(robust)
//trinary hukou (Predicted Probabilities) */
margins hukou2#wave
/* figure */
marginsplot, xdimension(wave) ///
    title("Individuals Born After 1965") ///
    xtitle("Age of Individual (2011–2020)") ytitle("Pain Prevalance") ///
    xlabel(2011 "46" 2013 "48" 2015 "50" 2018 "53" 2020 "55") ///
    legend(order(1 "Urban Hukou" 2 "Rural Hukou in Urban" 3 "Rural Hukou in Rural") title("Hukou Status")) 			
** table n9
est sto n9  	  
esttab n9, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")		
	
	
**RE Binary Hukou robust check

xtlogit prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education i.hukou1##i.wave i.marital ///
      i.gender i.cohort_his, re or	 	
** table n10
est sto n10  	  
esttab n10, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")		
	  
	  
xtlogit prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education i.hukou1##i.wave i.marital ///
      i.gender if cohort_hist == 1, re
** table n11
est sto n11  	  
esttab n11, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")	
	
xtlogit prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education i.hukou1##i.wave i.marital ///
      i.gender if cohort_hist == 2, re or		  
** table n12
est sto n12  	  
esttab n12, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")		
	
xtlogit prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education i.hukou1##i.wave i.marital ///
      i.gender if cohort_hist == 3, re or	
** talbe n13
est sto n13  	  
esttab n13, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")		
	
xtlogit prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education i.hukou1##i.wave i.marital ///
      i.gender if cohort_hist == 4, re or		 
** table n14
est sto n14  	  
esttab n14, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")	
	
bysort cohort_hist: xtlogit xtlogit prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education i.hukou1##i.wave i.marital ///
      i.gender i.cohort_his, re or	 

**RE trinary Hukou robust check

xtlogit prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education ib3.hukou2##i.wave i.marital ///
      i.gender i.cohort_his, re or	 	
** table n10
est sto n10  	  
esttab n10, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")		
	  
	  
xtlogit prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education ib3.hukou2##i.wave i.marital ///
      i.gender if cohort_hist == 1, re
** table n11
est sto n11  	  
esttab n11, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")	
	
xtlogit prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education ib3.hukou2##i.wave i.marital ///
      i.gender if cohort_hist == 2, re or		  
** table n12
est sto n12  	  
esttab n12, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")		
	
xtlogit prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education ib3.hukou2##i.wave i.marital ///
      i.gender if cohort_hist == 3, re or	
** talbe n13
est sto n13  	  
esttab n13, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")		
	
xtlogit prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education ib3.hukou2##i.wave i.marital ///
      i.gender if cohort_hist == 4, re or		 
** table n14
est sto n14  	  
esttab n14, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")	
	
bysort cohort_hist: xtlogit xtlogit prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education i.hukou2##i.wave i.marital ///
      i.gender i.cohort_his, re or	 
	  
	  
	  
***hukou1 cohort interaction robust check
xtgee prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education i.hukou1##i.cohort_hist i.wave i.marital ///
      i.gender, family(binomial) link(logit) corr(exchangeable) eform vce(robust)
** table m2
est sto m2  	  
esttab m2, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")	

***hukou2 cohort interaction robust check
xtgee prevalence i.pche_quartile i.arthritis_pre_2011 i.hypertension_pre_2011 i.dyslipidemia_pre_2011 i.diabetes_pre_2011 i.education i.hukou2##i.cohort_hist i.wave i.marital ///
      i.gender, family(binomial) link(logit) corr(exchangeable) eform vce(robust)
** talbe m3
est sto m3  	  
esttab m3, eform ///
    cells("b(fmt(3)) ci(star par( ( - ) ) fmt(3))") ///
    star(† 0.10 * 0.05 ** 0.01 *** 0.001) ///
    label varlabels(_cons Constant) ///
    interaction(" # ") ///
    nobaselevels ///   <-- 替代 drop(*.base)
    nodepvars nonumbers ///
    title("GEE Models for Pain Prevalence")		
	


*** Fraction Figure: LOWESS version
*** 先修改年龄变量，原 age 是基线年龄

drop age
gen age = wave - birth

preserve

drop if missing(prevalence, cohort, age, hukou)

collapse ///
    (mean) pain_rate = prevalence ///
    (count) cell_n = prevalence, ///
    by(hukou cohort age)

preserve

drop if missing(prevalence, cohort, age, hukou)

* 避免极高龄小样本和LOWESS边界效应
keep if age <= 90

twoway ///
    (lowess prevalence age if cohort == 1, ///
        bwidth(.4) lpattern(solid) lwidth(medthick)) ///
    (lowess prevalence age if cohort == 2, ///
        bwidth(.4) lpattern(dash) lwidth(medthick)) ///
    (lowess prevalence age if cohort == 3, ///
        bwidth(.4) lpattern(shortdash) lwidth(medthick)) ///
    (lowess prevalence age if cohort == 4, ///
        bwidth(.4) lpattern(dot) lwidth(medthick)), ///
    by(hukou, ///
        cols(2) ///
        note("") ///
        title("") ///
        graphregion(color(white))) ///
    legend( ///
        order(1 "Pre-1945" ///
              2 "1945–1954" ///
              3 "1955–1964" ///
              4 "Post-1965") ///
        rows(2) ///
        position(6)) ///
    xtitle("Age") ///
    ytitle("Fraction reporting pain") ///
    xlabel(45(5)90, labsize(small)) ///
    ylabel(.15(.05).50, ///
        format(%4.2f) ///
        angle(horizontal) ///
        labsize(small)) ///
    yscale(range(.15 .50)) ///
    graphregion(color(white)) ///
    plotregion(color(white))

restore

**Fraction Figure: 5-year weighted running average

ssc install rangestat

*** Fraction Figure: 5-year weighted running average

preserve

drop if missing(prevalence, cohort, age, hukou)

* 限制到45–90岁
keep if inrange(age, 45, 90)

* 每个 hukou × cohort × age 单元：
* pain_cases = 报告疼痛的人次
* cell_n     = 总人次
collapse ///
    (sum) pain_cases = prevalence ///
    (count) cell_n = prevalence, ///
    by(hukou cohort age)

* 计算中心5岁窗口：age-2 到 age+2
* 分别加总疼痛人数和总人数
rangestat ///
    (sum) window_cases = pain_cases ///
          window_n     = cell_n, ///
    interval(age -2 2) ///
    by(hukou cohort)

* 加权移动平均疼痛率
gen pain_ma5 = window_cases / window_n

* 可选：要求每个5岁窗口至少有一定样本量
drop if window_n < 100

label define hukou_lbl ///
    0 "Rural Hukou" ///
    1 "Urban Hukou", replace
label values hukou hukou_lbl

label define cohort_lbl ///
    1 "Pre-1945" ///
    2 "1945–1954" ///
    3 "1955–1964" ///
    4 "Post-1965", replace
label values cohort cohort_lbl

twoway ///
    (line pain_ma5 age if cohort == 1, ///
        sort lpattern(solid) lwidth(medthick)) ///
    (line pain_ma5 age if cohort == 2, ///
        sort lpattern(dash) lwidth(medthick)) ///
    (line pain_ma5 age if cohort == 3, ///
        sort lpattern(shortdash) lwidth(medthick)) ///
    (line pain_ma5 age if cohort == 4, ///
        sort lpattern(dot) lwidth(medthick)), ///
    by(hukou, ///
        cols(2) ///
        note("") ///
        title("") ///
        graphregion(color(white))) ///
    legend( ///
        order(1 "Pre-1945" ///
              2 "1945–1954" ///
              3 "1955–1964" ///
              4 "Post-1965") ///
        rows(2) ///
        position(6)) ///
    xtitle("Age") ///
    ytitle("Fraction reporting pain") ///
    xlabel(45(5)90, labsize(small)) ///
    ylabel(.15(.05).50, ///
        format(%4.2f) ///
        angle(horizontal) ///
        labsize(small)) ///
    yscale(range(.15 .50)) ///
    graphregion(color(white)) ///
    plotregion(color(white))

graph export "Figure1_running_average_5year.png", ///
    replace width(3000)

restore