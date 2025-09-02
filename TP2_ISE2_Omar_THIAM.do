
  
************************************************************************
**	     ECONOMETRIE DES VARIABLES QUALITATIVES : TP2                 **
**                      ---------------------			              **
**						ISE2 2024/2025, ENSAE					      **
**                      ---------------------					      **
**             	     Réalisé par : Omar THIAM			              **
**                      ---------------------				     	  **
**            Enseignant : M. Mamadou Abdoulaye DIALLO,               **
**                Ingénieur Statisticien Economiste                   **
************************************************************************

  * Configuration de l'environnement 
    ** Effacer les commandes exécutées et les résultats
	cls 
	
// 	** Creation des répertoires
// 	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP2"
// 	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP2\datafile"
// 	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP2\dofile"
// 	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP2\outputfile"
// 	capture mkdir "F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP2\support"

	** Fixation des repertoires de travail pour une bonne organisation du travail (Utilisation des macro)
	global dirdata="F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP2_ISE2-2025_Omar_THIAM\datafile"
	global dirdo="F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP2_ISE2-2025_Omar_THIAM\dofile"
	global diroutput="F:\ISE2\Semestre_2\UE_Econometrie_2\var qual\TP2_ISE2-2025_Omar_THIAM\outputfile"

* Installing packages necessaires
// 	ssc install tabout
// 	ssc install outreg2
// 	ssc install vselect


**--------------------------------------------**

*----- PARTIE A

**--------------------------------------------**


**----------------------------------------------------------------------------**

*----- Chargement et vue d'ensemble la base de données sur Stata

**----------------------------------------------------------------------------**
* Importer la base au format stata
    use "$dirdata\base_contrat.dta", clear
	browse
	
* Commande d'affichage et de suppression des labels de variables.
	** pour que toutes les commandes affichent les labels à cotés
	numlabel,add 
	** pour ne pas afficher le code des label
	numlabel,remove 

* Un apercu de la base de données		
		desc,short // La base contient 1480 observations pour 9 variables
		desc,simple
		
	desc // description de la base de données
	codebook // pour obtenir tous les details pour chaque var
	sum // description compacte de la base de données

**----------------------------------------------------------------------------**

*----- Pretraitement

**----------------------------------------------------------------------------**
	*Renommons quelques variables
	rename (b2 b3 b4 p0) (sexe age situat_matri statut_pauvrete)

* Detection de valeurs manquantes :
	misstable summarize sexe situat_matri milieu malade nbr_enfant age type_contrat nivinst statut_pauvrete

//On constate que deux variables presentent des valeures manquantes : malade (1) et nivinst (14).

***************************
*tabulation de quelque variable sans faire apparaitre les missing
	tab nivinst
	tab malade

*tabulation  en faisant apparaitre les missing
	tab nivinst, missing // 0,95% de valeurs manquantes
	tab malade, m // 0,07% de valeurs manquantes

*tabulation croisé
	tab nivinst milieu , m
	tab malade milieu , m

*imputation des données manquantes
*On choisit d'imputer par la modalité la + fréquente pour réduire les erreurs.
	replace nivinst = 1 if nivinst ==. & milieu ==2
	replace nivinst = 4 if nivinst ==. & milieu ==1

	replace malade = 2 if malade ==. & milieu ==1

*creation de la variable marie
	tab situat_matri
	gen marie = inrange(situat_matri,1,5)
	
	label var marie "Situation matrimoniale"
	label define marie_ 1 "Marié(e)" 0"Non marié(e)" 
	label values marie marie_
	tab marie
	
*Matrice de corrélation
	global var_initial sexe malade marie age milieu statut_pau~e nivinst nbr_enfant //situat_matri
	pwcorr type_contrat $var_initial, star(0.05) // Le type de contrat n'est pas correlé au sexe et à la santé de la personnne
	 
*Multicolinéarité
	estat vif // Pas de problème de multicolinéarité	

*Enregistrement de la base propre
	save "$diroutput\Base_propre.dta"
	use "$diroutput\Base_propre.dta",clear
	bro 	
	**----------------------------------------------------------------------------**

*--1--- On s’intéresse à la nature du contrat des travailleurs captée par la variable « type_contrat ». Sous quelles conditions, il est possible de modéliser cette variable. (maximum 5 lignes)

**----------------------------------------------------------------------------**
tab type_contrat

**----------------------------------------------------------------------------**

*--2-- Faire un tableau synthétique des différentes variables que vous jugez pertinentes. Commenter (maximum 5 lignes).

**----------------------------------------------------------------------------**

	**Liste initiale des variables de la base.
	global var_initial sexe malade marie age milieu statut_pau~e nivinst nbr_enfant //situat_matri
	
	vselect type_contrat $var_initial, backward aic

	stepwise, pr(.1): mlogit type_contrat $var_initial //df
// p = 0.8895 >= 0.1000  removing nbr_enfant
// p = 0.3750 >= 0.1000  removing sexe

	stepwise, pr(0.05) : mlogit type_contrat $var_initial
// p = 0.8895 >= 0.0500  removing nbr_enfant
// p = 0.3750 >= 0.0500  removing sexe

	stepwise, pr(0.01) : mlogit type_contrat $var_initial
// p = 0.8895 >= 0.0100  removing nbr_enfant
// p = 0.3750 >= 0.0100  removing sexe
// p = 0.0262 >= 0.0100  removing malade

* On remarque ce sont les memes variables qui ne sont pas globalement significatives. On supprime malade et nbr_enfant et on conservera sexe pour sa pertinence théorique.

*nommer la liste
	global var_expli_quali marie age milieu statut_pau~e nivinst //situat_matri nbr_enfant, malade et sexe

* Variable dependante
	tab type_contrat 
	
*Variables explicatives
	global var_expli_quali_ marie milieu statut_pau~e nivinst //situat_matri nbr_enfant, malade et sexe

foreach x of varlist $var_expli_quali {
	tab `x' type_contrat,m row nofreq chi2
}
	
* Statistique univariee des var explicatives
	foreach x of varlist $var_expli_quali_ {
	tabout `x'  using "$diroutput\stat_univariee.xls", append c(col) f(1) dpcomma h3("Tableau `x'")
}	

* Statistique bivariee des var explicatives
	foreach x of varlist $var_expli_quali_ {
		tabout `x' type_contrat using "$diroutput\stat_bivariee.xls", append c(col) f(1) dpcomma h3("Tableau `x'")
}	

**----------------------------------------------------------------------------**

*--3-- Estimer et présenter le modèle logit multinomial en fixant comme modalité de référence « CDI ». Commenter (maximum 10 lignes)

**----------------------------------------------------------------------------**	
	global var_expli age i.marie i.milieu i.nivinst i.statut_pauvrete
	
	mlogit type_contrat $var_expli, base (1)
	outreg2 using "$diroutput\estimation_coef_mlogit.xls", replace bdec(4) sdec(4) ctitle (Coef_mlogit) addstat(LR chi2, `e(chi2)',  Prob > χ2, `e(p)') 
	
// mlogtest, all 

**----------------------------------------------------------------------------**

*--4--- Estimer et présenter dans un tableau les risques relatifs. Commenter (maximum 10 lignes)

**----------------------------------------------------------------------------**

	mlogit type_contrat $var_expli, rrr base (1) //rrr = relative-risk ratios
outreg2 using "$diroutput\risque_relatif.xls", eform cti(rrr) see addstat(LR chi2, `e(chi2)',  Prob > χ2, `e(p)') replace


**----------------------------------------------------------------------------**

*--5--- Estimer et présenter dans un tableau les effets marginaux. Commenter (maximum 10 lignes)

**----------------------------------------------------------------------------**

	global var_expli age i.marie i.milieu i.nivinst i.statut_pauvrete
	
*categorisons toutes les variables avec i.chaque modalité devient une variable explicative car la commane mfx ne reconnait pas les i.

foreach x of varlist marie milieu nivinst statut_pauvrete {
	tab `x', gen (`x')
}


*On reprend l'estimation avec les variables dichotomisées.
* Retenez qu'on ne met pas les references dans le modele.
	global var_dicho age marie2 milieu2 nivinst2-nivinst5 statut_pauvrete2

	mlogit type_contrat $var_dicho, base (1)

	forvalues l=2/3 {
		mfx compute,  predict(outcome(`l'))
	outreg2 using "$diroutput\marginal_effect.xls", mfx ctitle(`l') append  dec(3)
	}
	
 * Exemple Interprétation
* comparer aux residents en milieu urbain, les habitants en mileu rural ont moins de chance d'avoir un CDD plutot qu'un CDI
	
**----------------------------------------------------------------------------**

*--6---Effectuer le test IIA. Commenter (maximum 5 lignes)

**----------------------------------------------------------------------------**

// qui mlogit type_contrat $var_expli, base(1)
// mlogtest, hausman



**--------------------------------------------**

*----- PARTIE B

**--------------------------------------------**



 *** Importation de la base

use "$dirdata\base_estimation_enfants.dta", clear
numlabel, add

// br caseid-v003 // Il s'agit d'une base individus (Enfants/Naissances)
misstable summarize midx
tab midx, missing

desc

rename (v025 v190 v208 v501 v716 child_sex b8 b11 m18 m55 ///
		v013) ///
		(milieu richesse nb_enfants statut_mat occupation_mere child_sex age_child lieu_accouchement ///
		 size_child_birth child_breast_milk ///
		 age_mere) // Renommée, mais n'intervenant pas dans le modele)

// v155 = literacy

/* Repondant = mere car V034 et v506?
v013  age répondant (mere ?)
v024 v101 region
v025 v102 milieu ---
v106 v149 Education ---
s108 Highest education Level
v131 ethnie
v152 Age chef de menage ?????????????????????
v190 Indice de richesse -----
v201 total children ever born, v218  number of living children
v208 births in last five years ---
v501 current marital status ----
v704 Partner occupation ?????????????
v716 respondant occupation

child_sex Sexe enfant
child_alive En vie ?
b8 current age of child
b11 preceding birth interval***********
m15 Place of delivery
m18 size of child at birth
m55 given child anything other than breast milk
m70 baby postnatal check within 2 months
h2 h3 h4 h5 h6 h7 h8 h9 h0
h10 ever had vaccination
hw4-hw12 Height/weight
szone ecological zone
smzone malaria zone
*/

global controle_I_B age_mere milieu richesse nb_enfants statut_mat occupation_mere /// 
					child_sex age_child lieu_accouchement size_child_birth child_breast_milk 
///////// Valeurs manquantes			
misstable summarize $controle_I_B // eliminer(lieu_accouchement child_breast_milk), corriger age_child

global controle_I_B age_mere milieu richesse nb_enfants statut_mat occupation_mere /// 
					child_sex age_child size_child_birth 

// Imputation age_child
tab age_child, m
misstable summarize age_child, generate(miss_)

bys  milieu age_mere : egen imp_age_child = mean(age_child)
replace age_child = imp_age_child if miss_age_child ==1 & imp_age_child!=.
replace age_child = round(age_child)

drop imp_age_child

tab age_child, m
============================================================================
///////// Description et reajustement varqual
cls
tab1 $controle_I_B

// nb_enfants
replace nb_enfants = 3 if nb_enfants==4
label define lab_nb_enfants 1"1" 2"2" 3"3 ou 4"
label value nb_enfants lab_nb_enfants


// Statut matrimonial
clonevar statut_mat_2 = statut_mat
rename (statut_mat statut_mat_2) (statut_mat_2 statut_mat)
replace statut_mat = 0 if statut_mat !=1
label define lab_statut_mat 1"Mariée" 0"Non mariée"
label value statut_mat lab_statut_mat

// Emploi mere
clonevar occupation_mere_2 = occupation_mere
rename (occupation_mere occupation_mere_2) (occupation_mere_2 occupation_mere)
replace occupation_mere = 1 if occupation_mere !=0
label define lab_occupation_mere 1"Travaille" 0"Ne travaille pas"
label value occupation_mere lab_occupation_mere

tab occupation_mere

// Size child births
tab size_child_birth // imp "ne sait pas" 0.25%

egen imp_size_child_birth = mode(size_child_birth)
replace size_child_birth = imp_size_child_birth if size_child_birth ==8



////////////////////////////// I.B : 1. Effet de la variable literacy sur les indicateurs de santé infantile
global i_controle_I_B i.(age_mere milieu richesse nb_enfants statut_mat occupation_mere /// 
					child_sex size_child_birth age_child ) 

tab1 stunted_growth Underweight emaciation, missing // Base déséquilibreé !!, Rééchantillonnage ?


////////// stunted_growth
tab stunted_growth, missing
logit stunted_growth i.literacy $i_controle_I_B, or
outreg2 using "$diroutput\I_B_1_compare_odds.xls" ,replace ctitle("Stunted Growth") dec(3) eform addstat(wald chi2, `e(chi2)',  Prob>chi2, `e(p)') ci
	

// Tests de validation
estat gof // 0.1395
estat classification // 80.08%
lroc // 0.6893
fitstat


///////// Underweight
tab Underweight, missing
logit Underweight i.literacy $i_controle_I_B, or
outreg2 using "$diroutput\I_B_1_compare_odds.xls" ,append ctitle("Underweight") dec(3) eform ///
	addstat(wald chi2, `e(chi2)',  Prob>chi2, `e(p)') ci
// Tests de validation
estat gof // 0.3660
estat classification // 83.65%
lroc // 0.6853
fitstat


//////// emaciation
tab emaciation, missing
logit emaciation i.literacy $i_controle_I_B, or
outreg2 using "$diroutput\I_B_1_compare_odds.xls" ,append ctitle("Emaciation") dec(3) eform ///
	addstat(wald chi2, `e(chi2)',  Prob>chi2, `e(p)') ci
// Tests de validation
estat gof // 0.0517
estat classification // 90.70%
lroc // 0.6663
fitstat


///////////////////////////////////////////// I.B : 2 

// Corrélation 2 à 2  (H0 = Variables indépendantes)
tetrachoric stunted_growth Underweight // Rejet de H0
tetrachoric stunted_growth emaciation // Rejet de H0
tetrachoric Underweight emaciation // Rejet de H0

// Modélisation effet, en tenant compte de la corrélation
xi : mvprobit (stunted_growth = i.literacy i.age_mere i.milieu i.richesse i.nb_enfants i.statut_mat i.occupation_mere  ///
								i.child_sex i.size_child_birth i.age_child) ///
			  (Underweight = i.literacy i.age_mere i.milieu i.richesse i.nb_enfants i.statut_mat i.occupation_mere  ///
								i.child_sex i.size_child_birth i.age_child) ///
			  (emaciation= i.literacy i.age_mere i.milieu i.richesse i.nb_enfants i.statut_mat i.occupation_mere  ///
								i.child_sex i.size_child_birth i.age_child)
			  
outreg2 using "$diroutput\I_B_2coef.xls", stats(coef ci) bdec(3) sdec(3) bfmt(f) addstat(wald chi2, `e(chi2)',  Prob>chi2, `e(p)') replace


********************************************************************************
*                                                                              *
*                                FIN DU TP2                                    *
*                                                                              *
********************************************************************************