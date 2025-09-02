
***************************************************************************
**	     ECONOMETRIE DES VARIABLES QUALITATIVES : PROJET FINAL           **

**                        ---------------------			                 **

**						  ISE2 2024/2025, ENSAE					         **

**                        ---------------------					         **

**             	        Réalisé par : Omar THIAM		                 **

**                         -------------------- 				     	 **

**               Enseignant : M. Mamadou Abdoulaye DIALLO,               **

**                   Ingénieur Statisticien Economiste                   **

***************************************************************************

**-----------------------------------------------------**

*----- QUESTIONS 1, 2 et 3

**-----------------------------------------------------**

* Configuration de l'environnement 
	cls 

	cd "." // donne le repertoire actif
// 		A defaut on peut le définir
	global wd"F:\ISE2\Semestre_2\UE_Econometrie_2\var qual" 

	cd "$wd"  // commande de changement de répertoire de travail
 
	** Creation des répertoires de travail
// 	capture mkdir "$wd\TP"
// 	capture mkdir "$wd\TP\datafile"
// 	capture mkdir "$wd\TP\dofile"
// 	capture mkdir "$wd\TP\outputfile"
// 	capture mkdir "$wd\TP\support"

	
** Fixation des repertoires de travail pour une bonne organisation du travail (Utilisation des macro)
	
	global dirdata="$wd\TP\datafile"
	global dirdo="$wd\TP\dofile"
	global diroutput="$wd\TP\outputfile"
	
*------------ Base ehcvm_individu_SEN2021.dta -----------------------------
	
    use "$dirdata\ehcvm_individu_SEN2021.dta", clear
// 	browse
// 	codebook
// 	desc 
	desc, short // obs : 63,530 , vars : 49
	isid hhid numind // identifiant unique

	order hhid numind menage vague
	keep activ7j activ12m age branch csp educ_hi grappe hhid hhweight internet menage milieu mstat nation numind region salaire sexe telpor salaire_sec //csp_sec  sectins sectins_sec vague diplome  educ_scol

	*Enregistrement de la base
	sort hhid numind
	save "$diroutput\base_individu.dta",replace
    use "$diroutput\base_individu.dta", clear
	browse	
	
// 	* Variables explicatives
// 	age diplome educ_hi milieu mstat region sexe telpor internet

	
*------------ Base base_welfare.dta--------------------------------------	

	use "$dirdata\ehcvm_welfare_SEN2021.dta", clear
// 	browse
	isid hhid // identifiant unique
// 	codebook
	desc, short //:   obs : 7,120 et vars : 30
	
	order hhid menage vague
	keep  hcsp heduc hgender hhid hhsize hhweight hmstat  pcexp zref //grappe hbranch dali dnal dtot menage milieu region vague
	sort hhid
	save "$diroutput\base_welfare.dta",replace
    use "$diroutput\base_welfare.dta", clear
	browse

// 	* Variables explicatives
// 	heduc hgender hhsize hmstat zref pcexp
	
**--------------------------------------------------------**
*--FUSION DES BASES
**--------------------------------------------------------**

	 use "$diroutput\base_welfare.dta", clear 
	merge 1:m hhid using "$diroutput\base_individu.dta"
	order hhid numind menage
	bro
	
	tab _merge // fusion parfaite
	drop numind menage nation grappe _merge
	
	duplicates report // Presence de 4 doublons 
	duplicates drop 
	
	save "$diroutput\base_fusion.dta", replace	
	use "$diroutput\base_fusion.dta", clear	
// 	bro
		
*-------------Creation de la variable dependante demandeurs d'emploi----

* CRÉATION DE LA VARIABLE "personne_en_emploi" (BIT ADAPTÉ AU SÉNÉGAL)
* Définition : Personnes de 15-59 ans occupées ou travailleurs familiaux (rémunérés ou non)

keep if age>=15 & age <=59 // Population en age de travailler = 32,240  dans l'échantillon 

* --------------------------------------------------------- *
* METHODE 1 : DÉFINITION LARGE (BIT STANDARD)
* --------------------------------------------------------- *

* Initialisation
gen emploi = 0  // Par défaut, "non en emploi"
* Critères d'inclusion :
	replace emploi = 1 if activ7j == 1 // 1. Occupés
	replace emploi = 1 if activ7j == 2 // 2. Travailleurs familiaux (TF) cherchant un emploi
	replace emploi = 1 if activ7j == 3 // 3. TF ne cherchant pas d'emploi

	tab emploi [iw=hhweight]  //Taux d'emploi: 51.96%

** Étiquetage
	label define lbl_emploi 0 "Non en emploi" 1 "En emploi"
	label values emploi lbl_emploi
	label var emploi "Statut d'emploi (définition large BIT)"
	
* --------------------------------------------------------- *
* METHODE 2 : DÉFINITION STRICTE
*- Emploi salarié 
*- Emploi non salarié
*- Travailleur familial non rémunéré. 
* --------------------------------------------------------- *

// Initialisation
	gen p_emploi = 0  // Par défaut, "non en emploi"

// Critères d'inclusion :
	* 1. Emploi salarié
	count if activ7j == 1 & (salaire != . | salaire_sec != .) // 4,728  Emplois salariés
	replace p_emploi = 1 if activ7j == 1 & (salaire != . | salaire_sec != .)

	* 2. Emploi non salarié 
	count if activ7j == 1 & (salaire ==0 | salaire_sec == 0) // 22 Emplois non salariés
	replace p_emploi = 1 if activ7j == 1 & (salaire ==0 | salaire_sec != 0)

	* 3. Travailleurs familiaux (TF) non remunéré
count if (activ7j == 2 | activ7j == 3) & (salaire == 0 | salaire == . | salaire_sec == 0 | salaire_sec == .) // 2,730 (TF) non remunéré
	replace p_emploi = 1 if (activ7j == 2 | activ7j == 3) & ///
						   (salaire == 0 | salaire == . | salaire_sec == 0 | salaire_sec == .)

// Statistiques pondérées
	tab p_emploi [iw=hhweight]  // Taux d'emploi estimé: 51.96%

// Étiquetage
	label define lbl_p_emploi 0 "Non en emploi" 1 "En emploi (avec revenu)"
	label values p_emploi lbl_p_emploi
	label var p_emploi "Statut d'emploi (définition stricte)"	

* --------------------------------------------------------- *
*-CONCLUSION
* --------------------------------------------------------- *

** Nous privilégions la deuxieme méthode qui colle parfaitement avec la définition donnée dans le rapport.	
	

**--------------------------------------------------------**
*--4--- Estimation du modèle
**--------------------------------------------------------**

* 4.1. Faire les traitements de données si nécessaire (données manquantes ou aberrantes, calcul de nouvelles variables, etc.) 

* --------------------------------------------------------- *
*-PETRAITEMENT DES DONNEES
* --------------------------------------------------------- *

** Variable age_recode
	recode age (15/24 = 1 "15-24ans") (25/34 = 2 "25-34ans") (35/44 = 3 "35-44ans") (45/59 = 4 "45-59ans"), gen(age_recode)
	label var age_recode "Classe d'age de la personne"
// 	tab age_recode
  
** Variable niv_edu	
	tab educ_hi, missing
	recode educ_hi (1=0 "Aucun") (2 3=1 "Primaire") (4 5 6 7=2 "Secondaire") (8 9=3 "Universitaire"), gen (niv_edu)
	label var niv_edu "Niveau d'instruction du répondant"
	tab niv_edu

** Variable heduc_recode	
	tab heduc, missing
	recode heduc (1=0 "Aucun") (2 3=1 "Primaire") (4 5 6 7=2 "Secondaire") (8 9=3 "Universitaire"), gen (heduc_recode)
	label var niv_edu "Niveau d'instruction du CM"
	tab heduc_recode

**Variable situation matrimoniale	
	tab mstat, missing // presence de 16 valeurs manquantes. 
	tab mstat milieu, missing // on 8 valeurs manquantes pour chaque milieu

*** On choisit d'imputer par le mode
	replace mstat = 1 if mstat ==. & milieu ==1
	replace mstat = 1 if mstat ==. & milieu ==2
*** recodage	
	tab mstat

	recode mstat (1=0 "Celibataire") (2 3=1 "Marie") (4 5 6 7=2 "Sans partenaire"), gen(sitmat)
	label var sitmat "Situation matrimoniale"
	tab sitmat

	**Creation de la variable statut_pauvrete
	gen statut_pauvre= (pcexp <= zref)
	label define pauvrete 0 "Non pauvre" 1 "pauvre"
	label values statut_pauvre pauvrete
	label var statut_pauvre "Statut de pauvrete"	
	tab statut_pauvre //  taux de pauvrete : 39.51 % 

* recodage de region en poles territoires selon la vision senegal 2050
recode region ///
    (1 = 1 "PT Dakar") ///
    (7 = 2 "PT Thies") ///
    (3 8 = 3 "PT Centre-Ouest(DL-LG)") ///
    (6 9 12 = 4 "PT Centre(KL-FT-KA)") /// 
    (4 = 5 "PT Nord(SL)") ///
    (11 = 6 "PT Nord-Est(MT)") ///
    (2 14 10 = 7 "PT Sud (ZG-SD-KD)") /// 
    (5 13 = 8 "PT Sud-Est (KC-TC)"), ///
    gen(PT_SN_2050)
    
	label var PT_SN_2050 "Pôles Territoriaux Sénégal 2050"
	
	tab PT_SN_2050, mi
	
	
	drop pcexp zref activ7j educ_hi mstat csp branch // salaire_sec
	save "$diroutput\base_finale.dta", replace
	use "$diroutput\base_finale.dta", clear	
	bro
	
	misstable summarize 
	misstable patterns
	
// ssc install tabmiss
	tabmiss

// ssc install mdesc
	mdesc

* Detection de oultiers pour l'unique var quanti. C'est la var hhsize

	graph box hhsize //presence de valeurs aberrantes

	sum hhsize, detail // presence de valeurs aberrantes
	replace hhsize=20 if hhsize >25
	replace hhsize=2 if hhsize <2

	graph box hhsize

* 4.2. multicolinératité

	global all_vars hgender hmstat milieu sexe sitmat hhsize activ12m telpor age_recode statut_pauvre PT_SN_2050 internet heduc_recode niv_edu

	global all_vars_ milieu sexe sitmat hhsize activ12m age_recode statut_pauvre PT_SN_2050 internet niv_edu

	regress p_emploi $all_vars_

	estat vif // Pas de problème de multicolinéarité	
//     Variable |       VIF       1/VIF  
// -------------+----------------------
//       sitmat |      1.96    0.511470
//   age_recode |      1.89    0.528827
//      hgender |      1.73    0.577221
//     internet |      1.64    0.609759
//       hmstat |      1.64    0.610964
//       telpor |      1.63    0.615197
//      niv_edu |      1.57    0.637252
//     activ12m |      1.38    0.726911
// heduc_recode |      1.36    0.735730
// statut_pau~e |      1.34    0.743572
//         sexe |      1.29    0.773799
//       milieu |      1.22    0.821953
//       hhsize |      1.21    0.825810
//   PT_SN_2050 |      1.11    0.904669
// -------------+----------------------
//     Mean VIF |      1.50

	pwcorr p_emploi $all_vars, star(0.01)	// statut_pauvre et heduc_recode non significative.

* 4.3. Estimer le modèle et les tests de validation 
	
**Liste initiale des variables de la base.
	global var_initial hgender hmstat milieu sexe sitmat hhsize activ12m telpor age_recode statut_pauvre PT_SN_2050  internet niv_edu // heduc_recode
	
	vselect p_emploi $var_initial, backward aic
	
*Les variables qui minimisent 'AIC sont : hgender hmstat milieu sexe sitmat hhsize activ12m age_recode internet niv_edu
	
* statut_pauvre, PT_SN_2050  n'ont pas un grand impact sur l'AIC mais du fait de leur importance, ces variables seront conservées.
	
	stepwise, pr(.01): logit p_emploi  $var_initial 

* Ces variables sont non significatives au seuil de 1% : telpor statut_pauvre hhsize hhsize sitmat milieu

* Estimation du modèle apres avoir une idée sur les varaibles.

	global var_expli b3.PT_SN_2050 b2.milieu b1.sexe i.(age_recode niv_edu internet statut_pauvre sitmat) hhsize // heduc_recode
	
* logit
logit p_emploi $var_expli

*=========== Tests de validation.

* Test de significativité globale du modele
// il est globalement significatif car  Prob > chi2   = 0.0000

* Le pseudo R2 = 0.1830 : le pouvoir predictif du modèle acceptable.

// * Test de spécification de Hosmer et Lemeshow
// 	estat gof // pvalue =  0.0000 < 0.05 -> Ho rejeté. Previsible en raison du nombre important d'observation.

*Matrice de confusion
	estat classif // 70.10% bien classifié

	* 50%
	estat classif //  70.10% de bonne prédiction
	* 70%
	estat classif, cutoff(.70) //  65.94% de bonne prédiction
	* 80%
	estat classif, cutoff(.80)  //  62.96% de bonne prédiction
	
	lroc // AUC= 0.7758 => 77.57 % des individus sont bien classés 

	fitstat //McFadden's R2 : 0.183 et McFadden's Adj R2 : 0.182

// Log-Lik Intercept Only:   -22345.884     Log-Lik Full Model:       -18257.270
// D(32211):                  36514.539     LR(20):                     8177.228
//                                          Prob > LR:                     0.000
// McFadden's R2:                 0.183     McFadden's Adj R2:             0.182
// Maximum Likelihood R2:         0.224     Cragg & Uhler's R2:            0.299
// McKelvey and Zavoina's R2:     0.307     Efron's R2:                    0.230
// Variance of y*:                4.748     Variance of error:             3.290
// Count R2:                      0.701     Adj Count R2:                  0.397
// AIC:                           1.134     AIC*n:                     36572.539
// BIC:                     -297866.666     BIC':                      -7969.609


**----------------------------------------------------------
*--5--- Présenter les résultats de l’étude 
**----------------------------------------------------------

* 5.1. Faire un bref aperçu des variables utilisées

 
	global var_expli i.(PT_SN_2050 sexe milieu niv_edu age_recode internet statut_pauvre heduc_recode sitmat) hhsize //  
	
*nommer la liste
	global var_expli_quali  PT_SN_2050 sexe milieu niv_edu age_recode internet statut_pauvre heduc_recode sitmat

* Variable dependante
	tab p_emploi [iw=hhweight] // taux d'emploi : 51.96%.
	
* Statistique univariee des var explicatives
	foreach x of varlist $var_expli_quali {
	tabout `x' [iw=hhweight] using "$diroutput\stat_univariee.xls", append c(col) f(1) dpcomma h3("Tableau `x'")
}	

* Statistique bivariee des var explicatives
	foreach x of varlist $var_expli_quali {
		tabout `x' p_emploi  [iw=hhweight] using "$diroutput\stat_bivariee.xls", append c(col) f(1) dpcomma h3("Tableau `x'")
}
	
* Par pole territoires 
	tab PT_SN_2050 p_emploi [iw = hhweight], row nofreq
// 	outreg2 using "$diroutput\PT_SN_2050.xls",replace dec(3) ctitle (Coefs) addstat(LR chi2, `e(chi2)',  Prob > χ2, `e(p)')

* Pour la seule variable quantitative (hhsize)
	tabstat hhsize [aw=hhweight] , stat(n mean median cv sd min max) by(p_emploi)

*Test de chi2
	foreach x of varlist $var_expli_quali {
	tab `x' p_emploi, freq row chi2
}
	
	
* 5.2. Présenter les résultats de l’estimation du modèle 

	global var_expli b3.PT_SN_2050 b2.milieu b1.sexe i.(age_recode niv_edu internet statut_pauvre sitmat) hhsize

	logit p_emploi $var_expli 
	
** Coefficients	
	outreg2 using "$diroutput\Estimat_OR_effetmargin.xls",replace dec(3) ctitle (Coefs) addstat(LR chi2, `e(chi2)',  Prob > χ2, `e(p)')
	
** Odd ratios
	outreg2 using "$diroutput\Estimat_OR_effetmargin.xls",append dec(3) ctitle(Oddsratio)  addstat(LR chi2, `e(chi2)',  Prob > χ2, `e(p)') eform


*Estimation séparée  (par poles territoires de a vision Sénégal 2050)
* Définir les variables explicatives
	global var_expli_comp b2.milieu b1.sexe i.(age_recode niv_edu internet statut_pauvre sitmat) hhsize //heduc_recode
	
* Créer un fichier Excel vide (remplacez le fichier existant)
	capture erase "$diroutput\oddsratio_Compare_.xls"

* Estimation nationale (hors boucle)
	logit p_emploi $var_expli_comp
	outreg2 using "$diroutput\oddsratio_Compare_.xls", replace dec(3) ctitle(National) ///
		addstat(LR chi2, `e(chi2)', Prob > χ2, `e(p)') eform
		
* Boucle sur les pôles territoriaux
	forvalues i = 1/8 {
		* Récupérer le libellé du pôle
		local pole_label : label (PT_SN_2050) `i'
		
		* Estimation pour le pôle courant
		preserve
		keep if PT_SN_2050 == `i'
		logit p_emploi $var_expli_comp
		
		* Export des résultats
		outreg2 using "$diroutput\oddsratio_Compare_.xls", append dec(3) ///
			ctitle("`pole_label'") ///
			addstat(LR chi2, `e(chi2)', Prob > χ2, `e(p)') eform
		restore
	}
	
* 5.3. Interpréter les résultats 

	// 	Voir le document pdf
	
	
**----------------------------------------------------------------------------**
**Methode 1
	local endog_vars PT_SN_2050 milieu sexe age_recode niv_edu internet statut_pauvre sitmat hhsize

* PT_SN_2050
global var_exogene i.(milieu sexe age_recode niv_edu internet statut_pauvre sitmat) hhsize
mlogit PT_SN_2050 $var_exogene 
capture predict residu, resid
capture logit p_emploi residu $var_exogene // coef non significatif donc pas d'endogénéité 


// * milieu
preserve 
recode milieu (2=0 "Rural") (1=1 "Urbain"), gen (MILIEU)
global var_exogene i.(PT_SN_2050 sexe age_recode niv_edu internet statut_pauvre sitmat) hhsize
logit MILIEU $var_exogene 
capture predict residu, resid
capture logit p_emploi residu $var_exogene // coef non significatif donc pas d'endogénéité 
restore

* sexe
preserve 
recode sexe (2=0 "Feminin") (1=1 "Masculin"), gen (SEXE)
	global var_exogene i.(PT_SN_2050 milieu age_recode niv_edu internet statut_pauvre sitmat) hhsize
	logit SEXE $var_exogene 
	capture predict residu, resid
	capture logit p_emploi residu $var_exogene // coef non significatif donc pas d'endogénéité 
restore

* age_recode
	global var_exogene i.(PT_SN_2050 milieu sexe niv_edu internet statut_pauvre sitmat) hhsize
	mlogit age_recode $var_exogene 
	capture predict residu, resid
	capture logit p_emploi residu $var_exogene // coef non significatif donc pas d'endogénéité 

* niv_edu
	global var_exogene i.(PT_SN_2050 milieu sexe age_recode internet statut_pauvre sitmat) hhsize
	logit niv_edu $var_exogene 
	capture predict residu, resid
	capture logit p_emploi residu $var_exogene // coef non significatif donc pas d'endogénéité 

* internet
global var_exogene i.(PT_SN_2050 milieu sexe age_recode niv_edu statut_pauvre sitmat) hhsize
logit internet $var_exogene 
capture predict residu, resid
capture logit p_emploi residu $var_exogene // coef non significatif donc pas d'endogénéité 

* statut_pauvre
global var_exogene i.(PT_SN_2050 milieu sexe age_recode niv_edu internet sitmat) hhsize
logit statut_pauvre $var_exogene 
capture predict residu, resid
capture logit p_emploi residu $var_exogene // coef non significatif donc pas d'endogénéité 

* sitmat
global var_exogene i.(PT_SN_2050 milieu sexe age_recode niv_edu internet statut_pauvre) hhsize
logit sitmat $var_exogene 
capture predict residu, resid
capture logit p_emploi residu $var_exogene // coef non significatif donc pas d'endogénéité 

* hhsize
global var_exogene PT_SN_2050 milieu sexe age_recode niv_edu internet statut_pauvre sitmat
reg hhsize $var_exogene 
capture predict residu, resid
capture reg p_emploi residu $var_exogene // coef non significatif donc pas d'endogénéité 
	

	
**----------------------------------------------------------------------------**
/*--6---conclusion et des implications de politiques économiques
**----------------------------------------------------------------------------**

	// 	Voir le document pdf

**----------------------------------------------------------------------------**
*--7--- Renseigner la bibliographie
**----------------------------------------------------------------------------**

	// 	Voir le document pdf


********************************************************************************
*                                                                              *
*                                FIN DU PROJET                                    *
*                                                                              *
********************************************************************************
	