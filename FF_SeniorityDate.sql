/********************************************************************************
 * Formula Name : Employment Seniority Date Adjustment       *
 * Formula Type : Employment Seniority Date Adjustment                                                *
 * Description  : Seniority Date Eligibility                          *
 * Detail       :                                                               *
 * Version   Author           Date        Description                           *
 * -------  -------------   -----------  ---------------------------            *
 *  1.0      Naveen GM.     10-05-2023    Initial Version                      *
*********************************************************************************/

DEFAULT for SENIORITY_ADJUST_COMMENT  is 'no adjustment' 
DEFAULT for SENIORITY_ADJUST_IN_DAYS  is 0 
DEFAULT for SENIORITY_ADJUST_IN_HOURS is 0 
DEFAULT for PREVIOUS_SENIORITY_EXIT_DATE is '1900/01/01 00:00:00' (DATE)
DEFAULT for EFF_DATE is '1900/01/01' (date)

DEFAULT FOR PER_PER_LATEST_REHIRE_DATE      is '4712/12/31 00:00:00' (date)
DEFAULT FOR PER_PERSON_ENTERPRISE_HIRE_DATE is '4712/12/31 00:00:00' (date)
DEFAULT for PER_REL_ACTUAL_TERMINATION_DATE is '4712/12/31 00:00:00' (date)
DEFAULT_DATA_VALUE FOR PER_SENDT_F_V3_SENIORITY_DATE      is '1901/01/01'(date)
DEFAULT_DATA_VALUE FOR PER_SENDT_F_V3_SENIORITY_DATE_CODE is 'XXX'

INPUTS ARE EFFECTIVE_START_DATE(DATE),
           EFFECTIVE_END_DATE  (DATE),
           BASE_SENIORITY_DATE (DATE), 
           PREVIOUS_SENIORITY_EXIT_DATE (DATE),
           SENIORITY_ADJUST_COMMENT(TEXT),
           SENIORITY_ADJUST_IN_DAYS (NUMBER),
           SENIORITY_ADJUST_IN_HOURS (NUMBER),
           AUTO_ADJUSTMENT_DAYS (NUMBER)

l_effective_dt = get_context(EFFECTIVE_DATE, '1951/01/01' (date))
l_rehire_dt    = PER_PER_LATEST_REHIRE_DATE
l_ent_hire_dt  = PER_PERSON_ENTERPRISE_HIRE_DATE
l_act_term_dt  = PER_REL_ACTUAL_TERMINATION_DATE
l_loa_adjust_days  = 0 
  
EFF_DATE                     = EFFECTIVE_START_DATE (DATE)
l_person_id                  = get_context(PERSON_ID, 0)
L_EFFECTIVE_DATE_SUSPEND_END ='4712/12/31'  (DATE)
L_EFFECTIVE_DATE_SUSPEND     ='4712/12/31'  (DATE)
L_EFFECTIVE_DATE_ACTIVE      ='1900/01/01'  (DATE)
L_EFFECTIVE_DATE_ACTIVE_END  ='1900/01/01'  (DATE)

l_log_data  = ess_log_write('[LUMX_BEN_SERVICE_DT] PREVIOUS_SENIORITY_EXIT_DATE = >' || to_char(PREVIOUS_SENIORITY_EXIT_DATE ))
l_log_data  = ess_log_write('[LUMX_BEN_SERVICE_DT] l_rehire_dt = >'   || to_char(l_rehire_dt))
l_log_data  = ess_log_write('[LUMX_BEN_SERVICE_DT] l_ent_hire_dt = >' || to_char(l_ent_hire_dt ))
l_log_data  = ess_log_write('[LUMX_BEN_SERVICE_DT] l_act_term_dt = >' || to_char(l_act_term_dt ))
l_log_data  = ess_log_write('[LUMX_BEN_SERVICE_DT] EFF_DATE = >' || to_char(EFF_DATE ))
l_log_data  = ess_log_write('[LUMX_BEN_SERVICE_DT] BASE_SENIORITY_DATE = >' || to_char(BASE_SENIORITY_DATE ))

    change_contexts(EFFECTIVE_DATE = l_ent_hire_dt)
    l_log_data  = ess_log_write('[LUMX_BEN_SERVICE_DT] EFFECTIVE_DATE = >' || to_char(l_effective_dt )) 
	l_log_data  = ess_log_write('[LUMX_BEN_SERVICE_DT] l_person_id = >' || to_char(l_person_id ))
 
			l_seniority_date = '1901/01/01'(date)
			i=1
              while (PER_SENDT_F_V3_SENIORITY_DATE.exists(i))
              loop
              ( 
              l_rule = PER_SENDT_F_V3_SENIORITY_DATE_CODE[i]
              l_log_data  = ess_log_write('[LUMX_BENEFIT_DATE] l_rule = >' || l_rule)
                 IF L_RULE = 'LUMX_BENEFITS_DATE' THEN
                 (             
                                l_seniority_date = PER_SENDT_F_V3_SENIORITY_DATE[i]
                                l_log_data  = ess_log_write('[LUMX_BENEFITS_DATE] l_seniority_date = >' || to_char(l_seniority_date ))
                                exit
                 )
              i= i+1
              )
    /* Moving the LOA Logic Outside Loop */
	/* This is Returning the Historic PRN Days  	*/
	l_data = get_value_set('LUMX_SENIORITY_PRN_VS','|=P_PERSON_ID='''||to_char(l_person_id)||'''' )
	l_log_data  = ess_log_write('[LUMX_PRN_DAYS] l_data = >' || l_data )
	/* This is to return the current LOA Days */
	l_curr_data = get_value_set('LUMX_ONGOING_LOA_DAYS','|=P_PERSON_ID='''||to_char(l_person_id)||'''' )
	l_log_data  = ess_log_write('[LUMX_ONGOING_LOA_DAYS] l_curr_data = >' || l_curr_data )	  
	IF isnull(l_curr_data) ='N' then 	
		(l_curr_data = '0')
	IF isnull(l_data) ='N' then 	
		(l_data = '0')		
    l_loa_adjust_days = to_number(l_data) + to_number(l_curr_data)  
    l_log_data  = ess_log_write('[LUMX_TOTAL_LOA_DAYS] l_loa_adjust_days = >' || to_char(l_loa_adjust_days ))
	
	if PREVIOUS_SENIORITY_EXIT_DATE WAS DEFAULTED 
	then  
    (	
	    if  (l_ent_hire_dt = l_rehire_dt) and l_act_term_dt = L_EFFECTIVE_DATE_SUSPEND
        then 
	    (
			EFF_DATE = l_ent_hire_dt
			SENIORITY_ADJUST_IN_DAYS =  -(l_loa_adjust_days)
			SENIORITY_ADJUST_COMMENT = 'No Adjustment Required 1'
			l_log_data  = ess_log_write('[SENIORITY_ADJUST_IN_DAYS] IF SENIORITY_ADJUST_IN_DAYS = >' || to_char(SENIORITY_ADJUST_IN_DAYS) )			
			l_log_data  = ess_log_write('[SENIORITY_ADJUST_COMMENT] l_curr_data = >' || SENIORITY_ADJUST_COMMENT )	  
			return EFF_DATE,SENIORITY_ADJUST_COMMENT, SENIORITY_ADJUST_IN_DAYS, SENIORITY_ADJUST_IN_HOURS
	     )
	    ELSE
         (
		   if (l_ent_hire_dt != l_rehire_dt) and l_act_term_dt = L_EFFECTIVE_DATE_SUSPEND
		   THEN
		    (EFF_DATE = l_ent_hire_dt
			SENIORITY_ADJUST_IN_DAYS =  -(l_loa_adjust_days)
			SENIORITY_ADJUST_COMMENT = 'Adjustment Required 2'
			l_log_data  = ess_log_write('[SENIORITY_ADJUST_IN_DAYS] IFELSE SENIORITY_ADJUST_IN_DAYS = >' || to_char(SENIORITY_ADJUST_IN_DAYS) )	
			l_log_data  = ess_log_write('[SENIORITY_ADJUST_COMMENT] l_curr_data = >' || SENIORITY_ADJUST_COMMENT )				
			return EFF_DATE,SENIORITY_ADJUST_COMMENT, SENIORITY_ADJUST_IN_DAYS, SENIORITY_ADJUST_IN_HOURS
			)
         )		 
	)
    else
   (
		   if (l_ent_hire_dt != l_rehire_dt)
		   THEN
		    (EFF_DATE = l_rehire_dt
			SENIORITY_ADJUST_IN_DAYS =  -(l_loa_adjust_days)
			SENIORITY_ADJUST_COMMENT = 'Adjustment Required 3'
			l_log_data  = ess_log_write('[SENIORITY_ADJUST_IN_DAYS] ELSE SENIORITY_ADJUST_IN_DAYS = >' || to_char(SENIORITY_ADJUST_IN_DAYS) )		
			l_log_data  = ess_log_write('[SENIORITY_ADJUST_COMMENT] l_curr_data = >' || SENIORITY_ADJUST_COMMENT )	
			return EFF_DATE,SENIORITY_ADJUST_COMMENT, SENIORITY_ADJUST_IN_DAYS, SENIORITY_ADJUST_IN_HOURS
			)
   ) 

return EFF_DATE, SENIORITY_ADJUST_COMMENT, SENIORITY_ADJUST_IN_DAYS, SENIORITY_ADJUST_IN_HOURS