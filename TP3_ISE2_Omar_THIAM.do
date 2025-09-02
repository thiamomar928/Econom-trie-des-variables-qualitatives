********************************************************************************
**----------------------------------------------------------------------------**
**				TP3 D'ECONOMETRIE DES VARIABLES QUALITATIVES                  **
**               REALISE PAR Omar THIAM, ELEVE ISE2 2024 /2025                **
**                SOUS LA SUPERVISION DE M. MAMADOU A. DIALLO                 **
**                    INGENIEUR STATISTICIEN ECONOMISTE                       **
**                          ENSEIGNANT A L'ENSAE                              **
**----------------------------------------------------------------------------**
********************************************************************************
 
* Configuration de l'environnement 
	cls 

	** Creation des répertoires
// 	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP3_ISE2-2025_Omar_THIAM\"
// 	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP3_ISE2-2025_Omar_THIAM\\datafile"
// 	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP3_ISE2-2025_Omar_THIAM\\dofile"
// 	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP3_ISE2-2025_Omar_THIAM\\outputfile"
// 	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP3_ISE2-2025_Omar_THIAM\\support"
// 	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP3_ISE2-2025_Omar_THIAM\\outputfile\coef"
// 	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP3_ISE2-2025_Omar_THIAM\\outputfile\stat"

	** Fixation des repertoires de travail pour une bonne organisation du travail (Utilisation des macro)
	global dirdata="F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP3_ISE2-2025_Omar_THIAM\datafile"
	global dirdo="F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP3_ISE2-2025_Omar_THIAM\dofile"
	global diroutput="F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP3_ISE2-2025_Omar_THIAM\outputfile"
	global coef="F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP3_ISE2-2025_Omar_THIAM\outputfile\coef"
	global stat="F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP3_ISE2-2025_Omar_THIAM\outputfile\stat"

* Installing packages necessaires
// 	ssc install tabout
// 	ssc install outreg2
// 	ssc install tabout //,replace
// 	ssc install vselect
	
* Importer la base au format stata
    use "$dirdata\base_labor_market_estimation.dta", replace
	browse
	numlabel,add 
// 	numlabel,remove 


**----------------------------------------------------------------------------**
	
*--0--- Description de la base et Preliminaires

**----------------------------------------------------------------------------**

* Un apercu de la base de données
		
	desc,short // La base contient 1300 observations pour 15 variables
	desc,simple // pour obtenir les noms des variables
//  	codebook,compact //description de la base de données avec les lables
	desc // description de la base de données
	codebook // pour obtenir tous les details pour chaque var
	sum // description compacte de la base de données
	
* Detection de valeurs manquantes :
	misstable summarize // Seules les variables ln_wage et  year_exp presentent des valeurs manquantes respectivement (615	et 565 respectivement)

	tab1 revenu ln_wage year_exp,m
	tab ln_wage, m
	*En tabulant les caracteristiques des deux variables alors revenu e t lnwage on remarque les 615 valeurs manquantes de ln_wage orresponds au 615 revenu nul de la variable revenu.

	tab year_exp if labor_part == 0 
	** etant donnée que toutes la obs manquantes sont celles des non travailleurs, on va poser l'hypothèse que leur nbre d'année d'expérience est nulle 
	replace year_exp = 0 if missing(year_exp)
	tab year_exp
// 	tab year_exp,m


* y a t-il des personnes sans revenu
	count if revenu==0 // 615 individus n'ont pas de revenu

	** Dichotomisation de la variable revenu en revenu
	recode revenu (0/0 = 1) (1/. = 2), gen(rev_c)
	label define lab_revenu 1 "pas de salaire" 2 "avec revenu" 
	label values rev_c lab_revenu
	tab rev_c // 47.31% des individus n'ont pas de revenu 

	** Vérifier que tous ceux qui ne travaillent pas n'ont pas de revenu
	tab labor_part rev_c // effectivement, tout ceux qui n'ont pas de revenu c'est parce qu'ils ne travailent pas

	** Variable age_recode
	recode age (18/24 = 1 "18-24ans") (25/30= 2 "25-30ans") (31/35=3  "30-35ans"),gen(age_recode)
	label def lab_age 1 "18-24ans" 2 "25-30ans" 3 "30-35ans"
	label values age lab_age
	label var age_recode "Tranche d'age de l'individu"
	
**----------------------------------------------------------------------------**

/*--1--- Déterminants du revenu en log et problème de modélisation*/

**----------------------------------------------------------------------------**

************* Variable dépendate *******************

	gen log_revenu=log(1+revenu) // *Creation de la var log_revenu

	histogram log_revenu if log_revenu !=0,  normal color(ltblue) name(graph1, replace) title("sans la censure")

	histogram log_revenu,  normal color(ltblue) title("avec censure")

************Choix des variables explicatives**************

**Liste initiale des variables de la base.
	global var_initial age nbr_enfant milieu stat_matrim nbr_year_e~c sexe avoir_enfant dependance niv_educ year_exp health_pro~m // region ln_wage labor_part 

	vselect  log_revenu $var_initial, backward aic
**vselect suggère de prendre les variables : age,year_exp, stat_matrim, avoir_enfant, dependance, niv_educ

	stepwise, pr(.5): reg log_revenu $var_initial //milieu et health_problem non signatificatives

	stepwise, pr(.5): tobit labor_part $var_initial //milieu et nbr_enfant non signatificatives

*********Correlation des variables

	**age vs year_exp
	regress age year_exp // Coef significatif donc on exclue l'une des variables
	**niv_educ vs nbr_year_educ
	tabulate niv_educ nbr_year_educ, chi2 // p-value=0,000 on exlue l'une des variables, soit nbr_year_educ
	** avoir_enfant vs nbr_enfant
	tabulate avoir_enfant nbr_enfant, exact //Fisher's exact=0.000 donc on exclue l'une des variables, soit nbr_enfant

	********** Choix final ************
	
* variables explicatives retenues sont : age, sexe, milieu, avoir_enfant, niv_educ, stat_matrim, health_problem

**----------------------------------------------------------------------------**

/*--2---Tableau synthétique des différentes variables explicatives*/

**----------------------------------------------------------------------------**

*Definions les listes
	global var_expli_quali milieu sexe age_recode niv_educ stat_matrim avoir_enfant health_problem

* Statistique univariee des var explicatives
	foreach x of varlist $var_expli_quali {
	tabout `x' using "$stat\stat_univariee_.xls", append c(col) f(1) dpcomma h3("Tableau `x'")
}	

* Statistique bivariee des var explicatives
	foreach x of varlist $var_expli_quali {
	tabout `x' rev_c using "$stat\stat_bivariee_.xls", append c(col) f(1) dpcomma h3("Tableau `x'")
}

**----------------------------------------------------------------------------**

 /*--3---OLS sur l'ensemble puis sur l'échantillon des travailleurs puis constatations*/

**----------------------------------------------------------------------------**

	reg log_revenu age sexe niv_educ stat_matrim milieu avoir_enfant health_problem, robust
	
*Verification de l'effet non linéaire entre age et age2
	gen age2=age*age
	reg log_revenu age age2 sexe niv_educ stat_matrim milieu avoir_enfant health_problem,robust
	
	global var_expl age age2 sexe niv_educ stat_matrim milieu avoir_enfant health_problem
	
* Modele Ensemble
	reg log_revenu $var_expl, robust
	outreg2 using "$coef\Resultat_estimation.xls", replace ctitle (ensemble)

*Modele travailleurs
	reg log_revenu $var_expl if labor_part ==1,robust
	outreg2 using "$coef\Resultat_estimation.xls", append ctitle (travailleurs)

* predire les revenus des non travailleurs
	reg log_revenu $var_expl, robust
	predict revenu_predit if labor_part == 0,xb
	sum revenu_predit
// 	drop revenu_predit

**----------------------------------------------------------------------------**
/*--4---Modèle de sélection de Heckman avec les mêmes variables. 
  	  	Interpréter le ratio de Mills. Puis commenter les résultats. 
		Prédire les revenus pour les non travailleurs 
		? Comparer les résultats des prédictions avec ceux de la question 3. 
		Commenter(maximum 10 lignes)*/
**----------------------------------------------------------------------------**
	/* variables susceptibles d'expliquer le fait de travailler ou non
	age
	sexe
	avoir_enfant
	milieu
	niv_educ
	stat_matrim
	year_exp
	health_problem
	*/
	global var_select age sexe niv_educ stat_matrim milieu avoir_enfant health_problem

// Modèle de selection de Heckman à deux etapes
	heckman log_revenu $var_select , select(labor_part=$var_select) twostep
	outreg2 using "$diroutput\Modele_Heckman_.xls", replace ctitle (Heckman) addstat(wald chi2, `e(chi2)',  Prob>chi2, `e(p)') //ci

// Interprétation ratio Mills

// Commentaires résultats

// Prédiction revenu non travailleurs
	heckman log_revenu $var_select , select(labor_part=$var_select) twostep
	predict pred_rev_heckman if labor_part == 0

// comparaison entre les predictions
	summ revenu_predit pred_rev_heckman

	tabstat revenu_predit pred_rev_heckman, stat(min max mean cv N) varwidth(32) columns(statistics)

** Comparaison à l'aide d'histogramme
	
	histogram revenu_predit, freq color(ltblue) title("Histogramme des revenus prédits par RL") xtitle("Revenu prédit") ytitle("Fréquence") bin(20)
	graph save G1, replace 

	histogram pred_rev_heckman, freq color(ltblue) title("Histogramme des revenus prédits par Heckman") xtitle("Revenu prédit") ytitle("Fréquence") bin(20)
	graph save G2, replace

	graph combine G1.gph G2.gph, col(1) iscale(1) xcommon ycommon

	tabstat pred_revenu pred_revenu_heckman variation_rev, stat(min max mean cv N) varwidth(32) columns(statistics)

**----------------------------------------------------------------------------**

/*--5---Est-ce que le fait d’être marié et le fait d’avoir un enfant sont-elles endogènes ? 
Justifier ? Quelles solutions préconisez-vous s’il y en a ? (maximum 5 lignes)*/

**----------------------------------------------------------------------------**

// Creation de variables.
	capture gen marie= (stat_matrim==1)

// Pour le modèle global avec la variable dependante log_revenu
	reg marie age sexe  milieu niv_educ year_exp health_problem
	capture predict residu_marie, resid
	reg log_revenu residu_marie age sexe milieu niv_educ year_exp health_problem //  coef non significatif donc pas d'endogénéité 

	reg avoir_enfant age sexe milieu niv_educ year_exp health_problem
	capture predict resid_avoir_enfant, resid
	reg log_revenu resid_avoir_enfant age sexe milieu niv_educ year_exp health_problem // coef non significatif donc pas d'endogénéité 

// Pour le modèle global avec la variable labor_part
	reg labor_part residu_marie age sexe milieu niv_educ year_exp health_problem //  coef non significatif donc pas d'endogénéité 

	reg labor_part resid_avoir_enfant age sexe milieu niv_educ year_exp health_problem // coef non significatif donc pas d'endogénéité.
	
	
********************************************************************************
*                                                                              *
*                                FIN DU TP3                                    *
*                                                                              *
********************************************************************************
