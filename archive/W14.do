*hyun woo kim, chungbuk national university, 2026


*probability, odds, log odds (logit)

	clear
	set seed 1234
	set obs 100
	gen prob=(_n/100)
	gen odds=prob/(1-prob)
	gen logit=ln(odds)
	
	*prob and odds
	graph twoway connected odds prob
	
	*prob and logit
	graph twoway connected logit prob, yline(0)




*problem 1

	webuse lbw, clear

	*scatterplots
	graph twoway (scatter low bwt) (lfit low bwt)
	graph twoway (scatter bwt lwt) (lfit bwt lwt)

	*comparing ols and logit
	est clear
	eststo: reg   bwt lwt
	eststo: reg   low lwt
	eststo: logit low lwt
	esttab, nogap wide

	*odds ratio
	logit low lwt, or
	logit low lwt
	di exp(_b[lwt])-1
	
	*predicted probabilities
	su lwt
	margins, at(lwt=(80(1)250))
	marginsplot, recast(line) recastci(rarea)



		
*problem 2

	webuse lbw, clear
	
	*comparing ols and logit
	est clear
	eststo a: reg   bwt smoke age lwt ht
	eststo b: reg   low smoke age lwt ht
	eststo c: logit low smoke age lwt ht
	esttab, nogap wide

	*predicted probabilities
	margins, by(smoke)
	marginsplot, recast(bar)
	
	*likelihood-ratio test
	eststo null: logit low
	eststo full: logit low smoke age lwt ht
	lrtest full null

	*akaike information criterion
	estat ic

	*pseudo-r2
	eret list
	di 1-(e(ll) / e(ll_0))                       //mcfadden
	di 1-(exp(e(ll_0))/exp(e(ll)))^(-(2/e(N)))   //cox-snell


	

*multinomial logit

	import delimited using "alligator.csv", clear
	encode food, gen(af)
	mlogit af length, base(3)

	*change the case category
	mlogit af length, base(2)

	/*non-simultaenous estimation
	ta food, gen(af)
	drop if af==2
	logit af1 length
	*/

	*plot predicted probabilities
	mlogit af length, base(3)
	margins, at(length=(1.24(0.1)3.89))
	marginsplot, noci
	
	
	
	
	
*ordered logit

	webuse nhanes2f, clear
	keep if !missing(health, black, female, age, diabetes)
	ologit health female black age
	su age
	margins, at(age=(20(1)74)) //predict(outcome(5))
	marginsplot

	*brant-wald test of parallel regression assumption
	omodel logit health female black age    //ssc install omodel
	
	*generalized ordered logit
	gologit2 health female black age		//ssc install omodel

	*goodness of fit
	est clear
	eststo null: ologit health
	eststo full: ologit health female black age
	lrtest full null          //likelihood-ratio test
	estat ic                  //information criteria
	di 1-(e(ll) / e(ll_0))    //mcfadden's r2
	

	