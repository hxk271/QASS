*hyun woo kim, chungbuk national university, 2026



*standardized coefficients

	*data prep
	import delimited using "data/attend.csv", clear
	drop if missing(termgpa, final, prigpa, hwrte, skipped)
	foreach i of varlist termgpa final prigpa hwrte skipped {
		qui su `i'
		gen `i'_z=(`i'-r(mean))/r(sd)
		}
	est clear
	eststo: reg termgpa_z final_z prigpa_z hwrte_z skipped_z
	eststo: reg termgpa   final   prigpa   hwrte   skipped, beta
	esttab, nogap wide beta


	
*mediation effect

	*data prep
	import delimited using "data/STARTUPS.csv", clear
	gen id=_n
	order id
	label var id "대학 아이디"
	label var startups "창업기업 수"
	label var research "대학 연구비 (100만 달러)"
	label var patents "특허 출원 수"
	label var duration "기술이전부서 연령(년)"
	compress
	
	*normalization of variables
	foreach i of varlist startups duration research {
		su `i'
		replace `i'=(`i'-r(mean))/r(sd)
		}
	
	*total effect of duration
	reg startups duration, beta
	scalar teff = _b[duration]
	di teff
	
	*direct effect of duration
	eststo: reg startups duration research, beta
	scalar deff = _b[duration]
	di deff
	
	*indirect effect of duration #2
	scalar ieff2 = _b[research]
	di ieff2
	
	*indirect effect of duration #1
	eststo: reg research duration, beta
	scalar ieff1 = _b[duration]
	di ieff1
	
	*total effect of duration
	di deff + (ieff1 * ieff2)
	di teff
	


	
	
	
	
*multiple mediators: not_smsa -> collgrad, union -> ln_wage
	
	*data prep
	webuse nlswork, clear
	keep if !missing(not_smsa, collgrad, union, ln_wage, south)
	est clear
	
	*normalization of variables
	foreach i of varlist not_smsa collgrad union ln_wage south {
		su `i'
		replace `i'=(`i'-r(mean))/r(sd)
		}
	
	*total effect
	eststo: reg ln_wage not_smsa south
	scalar teff=_b[not_smsa]
	di teff
	
	*direct effect and two indirect effects
	eststo: reg ln_wage not_smsa collgrad union south
	scalar deff=_b[not_smsa]
	di deff
	scalar ieff2_collgrad=_b[collgrad]      //via collgrad
	di ieff2_collgrad
	scalar ieff2_union=_b[union]            //via union  
	di ieff2_union
	
	*the rest of two indirect effects
	eststo: reg collgrad not_smsa south
	scalar ieff1_collgrad=_b[not_smsa]      //via collgrad
	di ieff1_collgrad
	eststo: reg union not_smsa south
	scalar ieff1_union=_b[not_smsa]        //via union
	di ieff1_union
	
	*total effect decomposition
	esttab, nogap                         //model 1 and 2 will suffice
	di (ieff1_collgrad*ieff2_collgrad) + (ieff1_union*ieff2_union) + deff
	di teff
	
	*percentages
	di deff/teff
	di (ieff1_collgrad*ieff2_collgrad)/teff
	di (ieff1_union*ieff2_union)/teff
	
	
	



*omitted variable bias

	*data prep
	webuse nlswork, clear
	drop if missing(age, race, nev_mar, c_city, collgrad, ln_wage, union, south)	

	*normalization of variables
	foreach i of varlist ln_wage union south {
		su `i'
		replace `i'=(`i'-r(mean))/r(sd)
		}
		
	*model specification: south (X) -> union (M) -> ln_wage (Y)
	global control "age c.age#c.age i.race nev_mar c_city collgrad"
	est clear

	*full model (with union)
	eststo: reg ln_wage union south $control
	scalar b_f=_b[south]
	di b_f

	*reduced model (without union)
	eststo: reg ln_wage       south $control
	scalar b_r=_b[south]
	di b_r

	esttab, wide
	
	*omitted variable bias
	di b_r                 //total effect of south
	di b_f                 //direct effect of south via union
	di b_r - b_f           //indirect effect of south via union
	di (b_r - b_f) / b_r   //percentage

	
	
