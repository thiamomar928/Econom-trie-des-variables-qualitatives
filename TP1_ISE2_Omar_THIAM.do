
************************************************************************
**	     ECONOMETRIE DES VARIABLES QUALITATIVES : TP1                 **
**                      ---------------------			              **
**						ISE2 2024/2025, ENSAE					      **
**                      ---------------------					      **
**             	     Réalisé par : Omar THIAM			              **
**                      ---------------------				     	  **
**            Enseignant : M. Mamadou Abdoulaye DIALLO,               **
**                Ingénieur Statisticien Economiste                   **
************************************************************************


* Configuration de l'environnement 
	cls 
	
	** Creation des répertoires
/*	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP1"
	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP1\datafile"
	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP1\dofile"
	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP1\outputfile"
	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP1\support"
*/
	** Fixation des repertoires de travail pour une bonne organisation du travail (Utilisation des macro)
	global dirdata="F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP1_ISE2-2025_Omar_THIAM\datafile"
	global dirdo="F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP1_ISE2-2025_Omar_THIAM\dofile"
	global diroutput="F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP1_ISE2-2025_Omar_THIAM\outputfile"


* Installing packages necessaires
// 	ssc install tabout //,replace
// 	ssc install outreg2
// 	ssc install coefplot, replace
// 	ssc install vselect
// 	ssc install fitstat

**----------------------------------------------------------------------------**

*--2--- Charger la base de données sur Stata

**----------------------------------------------------------------------------**

    use "$dirdata\base_R9_sen_afro.dta", clear
	browse
* Commande d'affichage et de suppression des labels de variables.
	** pour que toutes les commandes affichent les labels à cotés
	numlabel,add 
	** pour ne pas afficher le code des label
	numlabel,remove 


* Desciption générale de la base de données
// codebook
// desc 
// duplicates report iden

**----------------------------------------------------------------------------**

/*--3---Veuillez construire une variable dichotomique qui permet d’identifier les personnes vaccinées contre la Covid-19. Expliquer*/

**----------------------------------------------------------------------------**

	** Variable vaccin
	gen vaccin= (Q58A==1) // cond(Q58A==1,1,0) pour une variable sans valeur manquante.
	label var vaccin "Décision de se faire vacciner"
	lab define lab_vaccin 1 "Oui " 0 "Non"
	label values vaccin lab_vaccin

**----------------------------------------------------------------------------**
	
** Pretraitement

**----------------------------------------------------------------------------**

	** Variable age_recode
	recode Q1(18/35 = 1 "18-35ans") (36/59 = 2 "36-59ans") (60/. = 3 "60ans et plus"),gen(age_recode)
	label def lab_age 1 "18-35ans" 2 "36-59ans" 3 "60ans et plus"
	label values age lab_age
	label var age_recode "Classe d'age de la personne"
	
	** Variable milieu_urb
	gen milieu_urb =(URBRUR==1)
	label var milieu_urb "Milieu de residence"
	lab define lab_milieu 1 "Urbain " 0 "Rural"
	label values milieu_urb lab_milieu
	
	** Variable niv_edu	
	recode Q94 (0 1 98=0 "Aucun") (2 3=1 "Primaire") (4 5=2 "Secondaire") (6 7 8 9=3 "Universitaire"), gen (niv_edu)
	label var niv_edu "Niveau d'instruction du répondant"
	
	** Variable tombe_malade de la COVID	
	gen tombe_malade=(Q57A==1)
    
	label var tombe_malade "Être tombé malade, ou testé positif du COVID-19"
	lab define lab_malade 1 "Oui" 0 "Non"
	label values tombe_malade lab_malade
	
	** Variable Sexe_homme	
	gen Sexe_homme=(Q100==1)

	lab var Sexe_homme "Sexe de la personne"
	label define lab_sexe 1 "Homme" 0 "Femme"
	label values Sexe_homme lab_sexe
	
	** Variable Activité principale Q93B
	recode Q93B (0 1 2 9998 9999=0 "sans-emploi") (3 4 5 7=1 "Travailleurs pour son propre compte") (6 8 10=2 "Employés/ouvriers") (9 11 12=3 "Cadres"), gen (Activ_prin)
	label var Activ_prin "Activité principale de la personne"
// 	tab Activ_prin,m

	** Variable Opinion sur la Gestion de la Covid Q60 : Opinion sur la gestion de la COVID-19
// 	 tab Q60, m
	recode Q60 (1 2 9=0 "Mauvaise") (3 4=1 "Bonne"), gen(op_gestion)
	label var op_gestion "Opinion sur la Gestion de la Covid"
	tab op_gestion ,m

	** Variable Confiance au gouvernement Q59
// 	confiance au gouvernement sur la fiabilité du vaccin proposé.?
	recode Q59 (1=0 "Pas du coup") (2 3=1 "Un peu") (4 9=2 "Beaucoup"), gen(conf_gouv_vaccin)
	label var conf_gouv_vaccin "Niveau de confiance du vaccin"

// 	tab conf_gouv_vaccin

	** Variable somme_private
	recode Q6A-Q6E (9=0)
	egen somme_private=rowtotal(Q6A-Q6E)

	** Variable live_pov_index
	gen live_pov_index=somme_private/5
	label var live_pov_index "Indice moyen de pauvrete"
    //tabstat live_pov_index, by(niv_edu)

	**Selection des variables et Enregistration de la base
	keep RESPNO withinwt_hh vaccin age_recode milieu_urb niv_edu tombe_malade Sexe_homme Activ_prin op_gestion conf_gouv_vaccin live_pov_index

	*Enregistrement de la base
	save "$diroutput\base_R9_sen_afro_reduite.dta",replace

    use "$diroutput\base_R9_sen_afro_reduite.dta", clear
	browse	

	* Un apercu de la base de données
			
		desc,short // La base contient 1,200 observations pour 12 variables
		desc,simple // pour obtenir les noms des variables

// RESPNO        age_recode    tombe_malade  op_gestion
// withinwt_hh   milieu_urb    Sexe_homme    conf_gouv_~n
// vaccin        niv_edu       Activ_prin    live_pov_i~x

* Detection de valeurs manquantes :
misstable summarize RESPNO age_recode tombe_malade Activ_prin milieu_urb Sexe_homme conf_gouv_~n vaccin niv_edu op_gestion live_pov_i~x
//Pas de valeurs manquantes pour toutes les variables.


*Matrice de corrélation
	pwcorr vaccin  age_recode Sexe_homme niv_edu milieu_urb tombe_malade conf_gouv* live_pov_index, star(0.05) 
	 
*Multicolinéarité
regress vaccin Sexe_homme milieu_urb niv_edu age_recode tombe_malade Activ_prin  op_gestion conf_gouv~n
	estat vif // Pas de problème de multicolinéarité	
	

**----------------------------------------------------------------------------**
	
/*--4---Présenter un tableau descriptif des différentes variables que vous jugez pertinentes pour étudier les raisons de la vaccination. Commenter*/	
**----------------------------------------------------------------------------**

	**Liste initiale des variables de la base.
	global var_initial age_recode milieu_urb niv_edu tombe_malade Sexe_homme Activ_prin op_gestion conf_gouv_vaccin live_pov_index //RESPNO withinwt_hh
	
	vselect vaccin $var_initial, backward aic
**vselect suggère de ne pas prendre les variables : .....

/*Cette commande sélectionne automatiquement, parmi la liste de variables contenues dans $var_initial, celles qui expliquent le mieux la variable vaccin, en partant de toutes les variables puis en éliminant progressivement les moins utiles, sur la base du critère AIC.*/

	stepwise, pr(.1): logit vaccin $var_initial //df
// 	p = 0.9454 >= 0.1000  removing milieu_urb
// 	p = 0.6953 >= 0.1000  removing live_pov_index
// 	p = 0.6291 >= 0.1000  removing Activ_prin
// 	p = 0.1172 >= 0.1000  removing Sexe_homme
	
	stepwise, pr(0.05) : logit vaccin $var_initial
// p = 0.9454 >= 0.1000  removing milieu_urb
// p = 0.6953 >= 0.1000  removing live_pov_index
// p = 0.6291 >= 0.1000  removing Activ_prin
// p = 0.1172 >= 0.1000  removing Sexe_homme

	stepwise, pr(0.1) : probit vaccin $var_initial
// 	p = 0.8963 >= 0.1000  removing milieu_urb
// 	p = 0.7086 >= 0.1000  removing live_pov_index
// 	p = 0.6372 >= 0.1000  removing Activ_prin
// 	p = 0.1065 >= 0.1000  removing Sexe_homme

	stepwise, pr(0.1) : regre vaccin $var_initial
// 	p = 0.9761 >= 0.1000  removing milieu_urb
// 	p = 0.6443 >= 0.1000  removing Activ_prin
// 	p = 0.5957 >= 0.1000  removing live_pov_index
// 	p = 0.1408 >= 0.1000  removing Sexe_homme


* On remarque ce sont les memes variables qui ne sont pas globalement significatives. On supprime Activ_prin et live_pov_index et on conservera milieu et Sexe_homme pour leur pertinence théorique.

* nommer la liste
	global var_expli_quali Sexe_homme milieu_urb niv_edu age_recode tombe_malade  op_gestion conf_gouv~n // Activ_prin live_pov_i~x 

* Variable dependante
	tab vaccin [iw=withinwt_hh] 
	
* Statistique univariee des var explicatives
	foreach x of varlist $var_expli_quali {
	tabout `x' [iw=withinwt_hh] using "$diroutput\stat_univariee.xls", append c(col) f(1) dpcomma h3("Tableau `x'")
}	

* Statistique bivariee des var explicatives
	foreach x of varlist $var_expli_quali {
		tabout `x' vaccin  [iw=withinwt_hh] using "$diroutput\stat_bivariee.xls", append c(col) f(1) dpcomma h3("Tableau `x'")
}
	
*Test de chi2
	foreach x of varlist $var_expli_quali {
	tab `x' vaccin, freq row chi2
}

**----------------------------------------------------------------------------**

*--5---Estimation des modèles logit, probit et OLS

**----------------------------------------------------------------------------**

global var_expli_quali i.(Sexe_homme milieu_urb niv_edu age_recode tombe_malade op_gestion conf_gouv~n)

* logit
logit vaccin $var_expli_quali
outreg2 using "$diroutput\log_prob_OLS_vaccin.xls",replace dec(3) ctitle (Coef_logit) addstat(LR chi2, `e(chi2)',  Prob > χ2, `e(p)')

* probit 
probit vaccin $var_expli_quali
outreg2 using "$diroutput\log_prob_OLS_vaccin.xls", append dec(3) ctitle (Coef_probit) addstat(LR chi2, `e(chi2)',  Prob > χ2, `e(p)')

* OLS 
reg vaccin $var_expli_quali
outreg2 using "$diroutput\log_prob_OLS_vaccin.xls", append dec(3) ctitle (Coef_OLS) 

** Lequel des trois semble le meilleur ? Pourquoi ?

// Comparaison de modèles (AIC/BIC)
logit vaccin $var_expli_quali
estat ic // AIC= 1308.67 et BIC= 1369.751
lroc  // AUC= 0.7692

probit vaccin $var_expli_quali
estat ic  //AIC= 1309.465  et BIC= 1370.546
lroc    //AUC= 0.7691

reg vaccin $var_expli_quali
estat ic 

**----------------------------------------------------------------------------**

*--6---Estimation des Odds ratio et les effets marginaux-
      * Tests de validation puis qualité d'ajustemet
	  * Assurez-vous d’avoir effectué les différents tests de validation.
	  * Quel est le taux de bonne prédiction de votre modèle à 50%, 70% et 80% ?
	  * Interpréter les résultats.

**----------------------------------------------------------------------------**
// Assurez-vous d’avoir effectué les différents tests de validation.

* Test de significativité globale du modele
// il est globalement significatif car  Prob > chi2   = 0.0000

* Le pseudo R2 = 0.1712 : le pouvoir predictif du modèle est faible

* Test de spécification de Hosmer et Lemeshow
	estat gof // pvalue = 0.3202 > 0.05 -> Ho acceptée, le modèle est bien spécifié

*Matrice de confusion
	estat classif // 74.50% bien classifié

	lroc // AUC= 0.7692 => 77 % des individus sont bien classés 

// Quel est le taux de bonne prédiction de votre modèle à 50%, 70% et 80% ?

	* 50%
	** Par défaut, le seuil de classification (pour y=1) est à 0.5
	estat classif // 74.50% de bonne prédiction
	* 70%
	estat classif, cutoff(.70) // 70.42% de bonne prédiction
	* 80%
	estat classif, cutoff(.80)  // 67.50% de bonne prédiction
	fitstat //McFadden's R2 : 0.171 et McFadden's Adj R2 : 0.147
	
* Odd ratios
** Methode1 (avec or)
	logit vaccin $var_expli_quali, or
	outreg2 using "$diroutput\logit_OR_effetmargin.xls",replace dec(3) ctitle(Oddsratio)  addstat(LR chi2, `e(chi2)',  Prob > χ2, `e(p)')

**Methode2 (avec eform)
	logit vaccin $var_expli_quali
	outreg2 using "$diroutput\logit_OR_effetmargin.xls",replace dec(3) ctitle(Oddsratio)  addstat(LR chi2, `e(chi2)',  Prob > χ2, `e(p)') eform

* Effet marginaux
	margins, dydx(*)
	outreg2 using "$diroutput\logit_OR_effetmargin.xls", ctitle(mfx) see addstat(LR chi2, `e(chi2)',  Prob > χ2, `e(p)')


// Interpréter les résultats.
**----------------------------------------------------------------------------**

/*--7---Faire un tirage aléatoire stratifié (suivant le milieu de résidence) parmi les non vaccinés pour obtenir un nouvel échantillon dans lequel les personnes vaccinées représentent 50%.*/
		 
**----------------------------------------------------------------------------**

	tab vaccin  // taux de vaccination : 34,75% (417 obs)

** Taille du nouvel echantillon (Les 417 vaccinés vont représenter 40%)
	disp 417/0.5 // n = 834 individus dont 417 vaccinés
	disp 834-417 // 417 non vaccinés à tirer

** tirage stratifié selon le milieu 
	tab vaccin milieu_urb, nofreq row

	disp 417*0.4891 // 203.9547~ 204 non vacciné en milieu urbain
	disp 417*0.5109 // 213.0453 ~ 213 non vacciné en milieu  rural

	sample 204 if vaccin == 0 & milieu_urb == 1, count
	sample 213 if vaccin == 0 & milieu_urb == 0, count

*verification
	tab vaccin  // 50 - 50 vérifié
	tab vaccin milieu_urb, nofreq row // stratification respectée

*Enregistrement de la base stratifiée
	save "$diroutput\base_stratifie.dta" //,replace
	use "$diroutput\base_stratifie.dta",clear

**----------------------------------------------------------------------------**

*--8---Refaire l’estimation de la question 5
       *Comparer dans un tableau les coefficients des deux modèles logit. 
	   *Commenter les résultats

**----------------------------------------------------------------------------**

// global var_expli_quali i.(Sexe_homme milieu_urb niv_edu age_recode tombe_malade op_gestion conf_gouv~n)

    use "$diroutput\base_R9_sen_afro_reduite.dta", clear
* logit avec echantillon total
	logit vaccin $var_expli_quali
	outreg2 using "$diroutput\Logit_Compare.xls",replace dec(3) ctitle (Coef_logit_global) addstat(LR chi2, `e(chi2)',  Prob > χ2, `e(p)')

* logit avec echantillon stratifie
		use "$diroutput\base_stratifie.dta", clear
	logit vaccin $var_expli_quali
	outreg2 using "$diroutput\Logit_Compare.xls",append dec(3) ctitle (Coef_logit_stratifie) addstat(LR chi2, `e(chi2)',  Prob > χ2, `e(p)') 

**----------------------------------------------------------------------------**

*--9---Faire une estimation séparée (ensemble, urbain, rural) et présenter dans un même graphique les résultats des odds ratio.

**----------------------------------------------------------------------------**
    use "$diroutput\base_stratifie.dta", clear
// 	tab milieu_urb vaccin
// 	tab vaccin
**Ensemble
	logit vaccin $var_expli_quali
	estimates store or_ensemble
	outreg2 using "$diroutput\oddsratio_Compare.xls",replace dec(3) ctitle (oddsratio_logit_ensemble) addstat(LR chi2, `e(chi2)',  Prob > χ2, `e(p)') eform

**urbain
	preserve
	keep if milieu_urb==1
	estimates store or_urbain
	logit vaccin $var_expli_quali 
	outreg2 using "$diroutput\oddsratio_Compare.xls",append dec(3) ctitle (oddsratio_logit_urbain) addstat(LR chi2, `e(chi2)',  Prob > χ2, `e(p)') eform
	restore

**rural
	preserve
	keep if milieu_urb==0
	estimates store or_rural
	logit vaccin $var_expli_quali
	outreg2 using "$diroutput\oddsratio_Compare.xls",append dec(3) ctitle (oddsratio_logit_rural) addstat(LR chi2, `e(chi2)',  Prob > χ2, `e(p)') eform
	restore

// Graphique des odds ratio
* ssc install coefplot
	coefplot (or_ensemble), bylabel(ensemble)|| (or_urbain, label(Urbain) offset(.14)) (or_rural, label(Rural) offset(-.14)), bylabel(Milieu )||,
	coeflabels (
		1.sexe = "Genre (Réf.: Femme)"
		2.sexe = "Homme"
		1.milieu_res = "Milieu (Réf.: Rural)"
		2.milieu_res = "Urbain"
		1.niv_educ = "Niveau éducatif (Réf.: Aucun)"
		2.niv_educ = "Primaire"
		3.niv_educ = "Secondaire"
		4.niv_educ = "Universitaire"
		1.age = "Tranche d'âge (Réf.: 18-35 ans)"
		2.age = "36-59 ans"
		3.age = "60 ans et plus"
		1.malade = "A eu la Covid (Réf.: Non)"
		2.malade = "Oui"
		1.gestion = "Opinion gestion (Réf.: Mauvaise)"
		2.gestion = "Bonne"
		1.confiance = "Confiance vaccin (Réf.: Aucune)"
		2.confiance = "Un peu"
		3.confiance = "Beaucoup")
	 notick labsize(small) labcolor(black) labgap(2))  drop(_cons ) omitted   ciopts(recast(rcap)) 

**----------------------------------------------------------------------------**

*--10---Y a-t-il une variable susceptible d’être endogène au modèle ? Si  oui, quelle solution vous proposez ?
**----------------------------------------------------------------------------**

**Methode 1

* milieu_urb
	global var_exogene i.(Sexe_homme niv_edu age_recode tombe_malade op_gestion conf_gouv~n)
	logit milieu_urb $var_exogene 
	capture predict residu, resid
	logit vaccin residu $var_exogene //coef non significatif donc pas d'endogénéité 

* niv_edu
	global var_exogene i.(Sexe_homme milieu_urb age_recode tombe_malade op_gestion conf_gouv~n)
	logit niv_edu $var_exogene 
	capture predict residu, resid
	logit vaccin residu $var_exogene //coef non significatif donc pas d'endogénéité 

* age_recode
	global var_exogene i.(Sexe_homme niv_edu milieu_urb tombe_malade op_gestion conf_gouv~n)
	mlogit age_recode $var_exogene 
	capture predict residu, resid
	logit vaccin residu $var_exogene //coef non significatif donc pas d'endogénéité 

* tombe_malade
	global var_exogene i.(Sexe_homme niv_edu age_recode milieu_urb op_gestion conf_gouv~n)
	logit tombe_malade $var_exogene 
	capture predict residu, resid
	logit vaccin residu $var_exogene //coef non significatif donc pas d'endogénéité 

* op_gestion
	global var_exogene i.(Sexe_homme niv_edu age_recode tombe_malade milieu_urb conf_gouv~n)
	logit op_gestion $var_exogene 
	capture predict residu, resid
	logit vaccin residu $var_exogene //coef non significatif donc pas d'endogénéité
	
* conf_gouv
	global var_exogene i.(Sexe_homme niv_edu age_recode tombe_malade op_gestion milieu_urb)
	mlogit conf_gouv $var_exogene 
	capture predict residu, resid
	logit vaccin residu $var_exogene //coef non significatif donc pas d'endogénéité	
	
**Methode 2

// Définir la liste des variables à tester
local endog_vars milieu_urb niv_edu age_recode tombe_malade op_gestion conf_gouv

// Variables exogènes de base (sans la variable testée)
local base_vars Sexe_homme niv_edu age_recode tombe_malade op_gestion conf_gouv milieu_urb

foreach var of local endog_vars {
    // Créer la liste des variables exogènes en excluant la variable testée
    local other_vars : list base_vars - var
    
    // Afficher la variable en cours de test
    di "Test d'endogénéité pour: `var'"
    
    // Estimation du modèle (logit ou mlogit selon la variable)
    if inlist("`var'", "age_recode", "conf_gouv") {
        mlogit `var' i.(`other_vars')
    }
    else {
        logit `var' i.(`other_vars')
    }
    
    // Calcul des résidus et test
//     capture drop residu
	capture predict residu, resid
    logit vaccin residu i.(`other_vars')
    
    // Afficher un message clair sur le résultat
    di "Coefficient de residu pour `var': " _col(30) %5.3f _b[residu] 
    di "P-value: " _col(30) %5.3f 2*normal(-abs(_b[residu]/_se[residu]))
    di "----------------------------------------"
}	


********************************************************************************
*                                                                              *
*                                FIN DU TP1                                    *
*                                                                              *
********************************************************************************
