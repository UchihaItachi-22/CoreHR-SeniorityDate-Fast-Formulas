/********************************************************************************
 * Formula Name : Employment Seniority Date Adjustment       *
 * Formula Type : Employment Seniority Date Adjustment                                                *
 * Description  : Seniority Date Eligibility                          *
 * Detail       :                                                               *
 * Version   Author           Date        Description                           *
 * -------  -------------   -----------  ---------------------------            *
 *  1.0      Naveen GM.     10-05-2023    Initial Version                      *
*********************************************************************************/

DEFAULT FOR SENIORITY_ADJUST_COMMENT is 'no adjustment' 
DEFAULT FOR SENIORITY_ADJUST_IN_DAYS is 0 
DEFAULT FOR SENIORITY_ADJUST_IN_HOURS is 0 
DEFAULT FOR BASE_SENIORITY_DATE is '1900/01/01 00:00:00' (DATE)
DEFAULT FOR ACP_TERMINATION_DATE is '4712/12/31 00:00:00' (DATE)
DEFAULT FOR PER_PER_LATEST_TERMINATION_DATE is '4712/12/31 00:00:00' (DATE)
DEFAULT FOR PER_ASG_EMPLOYMENT_CATEGORY is 'NA'
DEFAULT FOR PREVIOUS_SENIORITY_EXIT_DATE is '1900/01/01 00:00:00' (DATE) 
DEFAULT FOR PER_PER_LATEST_REHIRE_DATE is '1900/01/01 00:00:00' (DATE)
DEFAULT FOR PER_SYS_DATE_TIME is 'NA'


INPUTS ARE 
EFFECTIVE_START_DATE (DATE), 
EFFECTIVE_END_DATE (DATE), 
BASE_SENIORITY_DATE (DATE), 
ACTION_CODE (TEXT), 
SENIORITY_DATE (DATE), 
UNION_NAME (TEXT),
PREVIOUS_SENIORITY_EXIT_DATE (DATE) 


L_temp = ESS_LOG_WRITE('****Start HR_SENIORITY_DATE_ADJMT_UNION Fast Formula****')

EFF_DATE = EFFECTIVE_START_DATE


L_PERSON_ID = get_context(PERSON_ID, -1)
L_EFF_DATE  = get_context(EFFECTIVE_DATE, '1900/01/01 00:00:00' (date))
L_SYSDATE = TRUNC(TO_DATE(PER_SYS_DATE_TIME))
L_EFFECTIVE_END_DATE=TO_char(EFFECTIVE_END_DATE,'YYYY-MM-DD')
	

L_temp = ESS_LOG_WRITE('Person ID : ' ||to_char(L_PERSON_ID) )
L_temp = ESS_LOG_WRITE('Effective date : ' ||to_char(L_EFF_DATE) )
L_temp = ESS_LOG_WRITE('SYSDATE : ' ||to_char(L_SYSDATE) )
L_temp = ESS_LOG_WRITE('L_EFFECTIVE_END_DATE : '||L_EFFECTIVE_END_DATE)
L_temp = ESS_LOG_WRITE('SENIORITY_DATE : '||TO_Char(SENIORITY_DATE))
L_temp = ESS_LOG_WRITE('UNION_NAME : '||UNION_NAME)
L_temp = ESS_LOG_WRITE('EFF_DATE : '||TO_Char(EFF_DATE))
L_temp = ESS_LOG_WRITE('ACP_TERMINATION_DATE : '||TO_Char(ACP_TERMINATION_DATE))
L_temp = ESS_LOG_WRITE('BASE_SENIORITY_DATE : '||TO_Char(BASE_SENIORITY_DATE))
L_temp = ESS_LOG_WRITE('EFFECTIVE_END_DATE : '||TO_Char(EFFECTIVE_END_DATE))
L_temp = ESS_LOG_WRITE('ACTION_CODE : '||ACTION_CODE)
L_temp = ESS_LOG_WRITE('PER_PER_LATEST_TERMINATION_DATE : '||TO_Char(PER_PER_LATEST_TERMINATION_DATE))
L_temp = ESS_LOG_WRITE('union_name : ' ||union_name )
L_temp = ESS_LOG_WRITE('PREVIOUS_SENIORITY_EXIT_DATE : '||TO_Char(PREVIOUS_SENIORITY_EXIT_DATE))


IF UNION_NAME = 'CNA / MDRH'
THEN(
/*Reduction in Force*/
	IF ACTION_CODE = 'REHIRE'
	then 
	(
		L_PER_PER_LATEST_TERMINATION_DATE=ADD_DAYS(PER_PER_LATEST_TERMINATION_DATE,-1)
		L_temp = ESS_LOG_WRITE('L_PER_PER_LATEST_TERMINATION_DATE : '||TO_Char(L_PER_PER_LATEST_TERMINATION_DATE))
		L_VAL_PARAM = '|=PERSON_ID='''||TO_CHAR(l_person_id)||''''||'|END_DATE='''||TO_CHAR(L_PER_PER_LATEST_TERMINATION_DATE,'DD-MM-YYYY')||''''
		L_temp = ESS_LOG_WRITE('L_VAL_PARAM : '||L_VAL_PARAM)
		L_TERMINATION_ACTION=GET_VALUE_SET('GET_TERMINATION_ACTION',L_VAL_PARAM)
		L_temp = ESS_LOG_WRITE('L_TERMINATION_ACTION = '||L_TERMINATION_ACTION)
		
		IF L_TERMINATION_ACTION = 'Reduction in Force'
		THEN
		(
			IF MONTHS_BETWEEN(EFF_DATE,L_PER_PER_LATEST_TERMINATION_DATE) < 12
			THEN 
			(
				L_temp = ESS_LOG_WRITE('Months between termination and rehire are less than 12')
				/*VALUE SET TO FETCH Seniority Date*/
				L_VAL_PARAM = '|=PERSON_ID='''||TO_CHAR(l_person_id)||''''||'|END_DATE='''||TO_CHAR(L_PER_PER_LATEST_TERMINATION_DATE,'DD-MM-YYYY')||''''
				L_temp = ESS_LOG_WRITE('L_VAL_PARAM : '||L_VAL_PARAM)
				L_Seniority_Date=TO_DATE(GET_VALUE_SET('GET_SENIORITY_DATE',L_VAL_PARAM))
				L_temp = ESS_LOG_WRITE('L_Seniority_Date = '||TO_CHAR(L_Seniority_Date))
				
				SENIORITY_ADJUST_IN_DAYS = DAYS_BETWEEN(BASE_SENIORITY_DATE,L_Seniority_Date)
				/*SENIORITY_ADJUST_IN_DAYS = SENIORITY_ADJUST_IN_DAYS + 1*/
				SENIORITY_ADJUST_COMMENT = 'Months between termination and rehire are less than 12'
				L_temp = ESS_LOG_WRITE('SENIORITY_ADJUST_IN_DAYS : '||TO_Char(SENIORITY_ADJUST_IN_DAYS))
			)
		)
	)
	
	
	IF (ACTION_CODE = 'CS_LOA_PERSONAL' or ACTION_CODE = 'CS_LOA_EML') and L_EFFECTIVE_END_DATE <> '4712-12-31'
	then 
	(
		L_temp = ESS_LOG_WRITE('Employee have LOA')
		SENIORITY_ADJUST_IN_DAYS = DAYS_BETWEEN(EFFECTIVE_END_DATE, EFF_DATE) 
		SENIORITY_ADJUST_IN_DAYS = -1*(SENIORITY_ADJUST_IN_DAYS + 1)
		SENIORITY_ADJUST_COMMENT = 'Employee have Unpaid Leave of Absence'
		L_temp = ESS_LOG_WRITE('CS_LOA_PERSONAL - SENIORITY_ADJUST_IN_DAYS : '||TO_Char(SENIORITY_ADJUST_IN_DAYS))
	)
)

IF (union_name = 'SEIU-UHW / MDRH - SMTC') OR (union_name = 'SEIU-UHW / MDRH - Professional') OR (union_name = 'SEIU-UHW / CSMC')
THEN
(
	/* Termination & Lay off*/
	IF ACTION_CODE = 'REHIRE'
	then 
	(
		L_PER_PER_LATEST_TERMINATION_DATE=ADD_DAYS(PER_PER_LATEST_TERMINATION_DATE,-1)
		L_temp = ESS_LOG_WRITE('L_PER_PER_LATEST_TERMINATION_DATE : '||TO_Char(L_PER_PER_LATEST_TERMINATION_DATE))
		L_VAL_PARAM = '|=PERSON_ID='''||TO_CHAR(l_person_id)||''''||'|END_DATE='''||TO_CHAR(L_PER_PER_LATEST_TERMINATION_DATE,'DD-MM-YYYY')||''''
		L_temp = ESS_LOG_WRITE('L_VAL_PARAM : '||L_VAL_PARAM)
		L_TERMINATION_ACTION=GET_VALUE_SET('GET_TERMINATION_ACTION',L_VAL_PARAM)
		L_temp = ESS_LOG_WRITE('L_TERMINATION_ACTION = '||L_TERMINATION_ACTION)
		
		IF L_TERMINATION_ACTION = 'Involuntary Termination'							
		THEN
		(
			IF MONTHS_BETWEEN(EFF_DATE,L_PER_PER_LATEST_TERMINATION_DATE) < 6
			THEN 
			(
				L_temp = ESS_LOG_WRITE('Months between termination and rehire are less than 6')
				/*VALUE SET TO FETCH Seniority Date*/
				L_VAL_PARAM = '|=PERSON_ID='''||TO_CHAR(l_person_id)||''''||'|END_DATE='''||TO_CHAR(L_PER_PER_LATEST_TERMINATION_DATE,'DD-MM-YYYY')||''''
				L_temp = ESS_LOG_WRITE('L_VAL_PARAM : '||L_VAL_PARAM)
				L_Seniority_Date=TO_DATE(GET_VALUE_SET('GET_SENIORITY_DATE',L_VAL_PARAM))
				L_temp = ESS_LOG_WRITE('L_Seniority_Date = '||TO_CHAR(L_Seniority_Date))
				
				SENIORITY_ADJUST_IN_DAYS = DAYS_BETWEEN(BASE_SENIORITY_DATE,L_Seniority_Date)
				/*SENIORITY_ADJUST_IN_DAYS = SENIORITY_ADJUST_IN_DAYS + 1*/
				SENIORITY_ADJUST_COMMENT = 'Months between termination and rehire are less than 6'
				L_temp = ESS_LOG_WRITE('SENIORITY_ADJUST_IN_DAYS : '||TO_Char(SENIORITY_ADJUST_IN_DAYS))
			)
		)
		
		IF L_TERMINATION_ACTION = 'Reduction in Force'									
		THEN
		(
			IF MONTHS_BETWEEN(EFF_DATE,L_PER_PER_LATEST_TERMINATION_DATE) < 12
			THEN 
			(
				L_temp = ESS_LOG_WRITE('Months between layoff and rehire are less than 12')
				/*VALUE SET TO FETCH Seniority Date*/
				L_VAL_PARAM = '|=PERSON_ID='''||TO_CHAR(l_person_id)||''''||'|END_DATE='''||TO_CHAR(L_PER_PER_LATEST_TERMINATION_DATE,'DD-MM-YYYY')||''''
				L_temp = ESS_LOG_WRITE('L_VAL_PARAM : '||L_VAL_PARAM)
				L_Seniority_Date=TO_DATE(GET_VALUE_SET('GET_SENIORITY_DATE',L_VAL_PARAM))
				L_temp = ESS_LOG_WRITE('L_Seniority_Date = '||TO_CHAR(L_Seniority_Date))
				
				SENIORITY_ADJUST_IN_DAYS = DAYS_BETWEEN(BASE_SENIORITY_DATE,L_Seniority_Date)
				/*SENIORITY_ADJUST_IN_DAYS = SENIORITY_ADJUST_IN_DAYS + 1*/
				SENIORITY_ADJUST_COMMENT = 'Months between layoff and rehire are less than 12'
				L_temp = ESS_LOG_WRITE('SENIORITY_ADJUST_IN_DAYS : '||TO_CHAR(SENIORITY_ADJUST_IN_DAYS))
			)
		)
		
	)
	
	IF (ACTION_CODE = 'CS_LOA') AND L_EFFECTIVE_END_DATE <> '4712-12-31'
	THEN 
	(	
		L_months = MONTHS_BETWEEN(EFFECTIVE_END_DATE,EFF_DATE)			
		L_temp = ESS_LOG_WRITE('L_months : '||TO_CHAR(L_months))		
		IF MONTHS_BETWEEN(EFFECTIVE_END_DATE,EFF_DATE) > 6								/* Assuming waiting period is 6 months */
		THEN
		(	
			L_months = MONTHS_BETWEEN(EFFECTIVE_END_DATE,EFF_DATE)			
			L_temp = ESS_LOG_WRITE('L_months : '||TO_CHAR(L_months))		
			L_temp = ESS_LOG_WRITE('Employee was in LOA for more than Waiting Period ')
			L_temp = ESS_LOG_WRITE('BASE_SENIORITY_DATE : '||TO_CHAR(BASE_SENIORITY_DATE))			
			/* SENIORITY_ADJUST_IN_DAYS = DAYS_BETWEEN(EFFECTIVE_END_DATE, EFF_DATE) */
			L_temp = ESS_LOG_WRITE('PER_PER_LATEST_REHIRE_DATE : '||TO_CHAR(PER_PER_LATEST_REHIRE_DATE))			
			SENIORITY_ADJUST_IN_DAYS = DAYS_BETWEEN(PER_PER_LATEST_REHIRE_DATE,EFFECTIVE_END_DATE) - 1
			/*SENIORITY_ADJUST_IN_DAYS = -1*(SENIORITY_ADJUST_IN_DAYS + 1)*/
			SENIORITY_ADJUST_COMMENT = 'Employee returned from LOA after waiting period'
			L_temp = ESS_LOG_WRITE('CS_LOA - SENIORITY_ADJUST_IN_DAYS : '||TO_CHAR(SENIORITY_ADJUST_IN_DAYS))
		)
	)
	
	
	L_EMP_CAT = PER_ASG_EMPLOYMENT_CATEGORY
	L_temp = ESS_LOG_WRITE('PER_ASG_EMPLOYMENT_CATEGORY : '||L_EMP_CAT)
	IF (L_EMP_CAT = 'CS_PER_DIEM')
	THEN
	(
		IF (L_EFFECTIVE_END_DATE <> '4712-12-31')
		THEN
		(
			L_temp = ESS_LOG_WRITE('Employee in Per Diem category from '||TO_Char(EFFECTIVE_START_DATE,'YYYY-MM-DD')||' to '||TO_Char(EFFECTIVE_END_DATE,'YYYY-MM-DD'))
			L_DAYS = DAYS_BETWEEN(EFFECTIVE_END_DATE, EFF_DATE) + 1
			L_VAL_PARAM = '|=PERSON_ID='''||TO_CHAR(l_person_id)||''''||'|EFF_DATE='''||TO_CHAR(EFF_DATE,'DD-MM-YYYY')||'|START_DATE='''||TO_CHAR(EFFECTIVE_START_DATE,'DD-MM-YYYY')||''''||'|END_DATE='''||TO_CHAR(EFFECTIVE_END_DATE,'DD-MM-YYYY')||''''
		)
		ELSE
		(
			L_temp = ESS_LOG_WRITE('Employee in Per Diem category from '||TO_Char(EFFECTIVE_START_DATE,'YYYY-MM-DD')||' to SYSDATE')
			L_DAYS = DAYS_BETWEEN(L_SYSDATE, EFF_DATE) + 1
			L_VAL_PARAM = '|=PERSON_ID='''||TO_CHAR(l_person_id)||''''||'|EFF_DATE='''||TO_CHAR(EFF_DATE,'DD-MM-YYYY')||'|START_DATE='''||TO_CHAR(EFFECTIVE_START_DATE,'DD-MM-YYYY')||''''||'|END_DATE='''||TO_CHAR(L_SYSDATE,'DD-MM-YYYY')||''''
		)
		L_temp = ESS_LOG_WRITE('Regular Days in Per Diem (L_DAYS) : '||TO_Char(L_DAYS))
		L_DAYS_PD = TO_NUMBER(GET_VALUE_SET('GET_DAYS_WORKED_PD',L_VAL_PARAM))
		IF ISNULL(L_DAYS_PD) = 'N' THEN
		(
			L_DAYS_PD = 0
		)
		L_temp = ESS_LOG_WRITE('Converted Days for EE in Per-Diem Assignment category ((Hours/1700)*365) (L_DAYS_PD) : '||TO_CHAR(L_DAYS_PD))
		SENIORITY_ADJUST_IN_DAYS = L_DAYS_PD - L_DAYS
		L_temp = ESS_LOG_WRITE('CS_PER_DIEM - SENIORITY_ADJUST_IN_DAYS (L_DAYS_PD - L_DAYS) : '||TO_CHAR(SENIORITY_ADJUST_IN_DAYS))
		SENIORITY_ADJUST_COMMENT = 'Seniority Date Adjusted as Employee was in Per Diem assignment category'
	)
)

L_temp = ESS_LOG_WRITE('****End HR_SENIORITY_DATE_ADJMT_UNION Fast Formula****')

RETURN EFF_DATE, SENIORITY_ADJUST_COMMENT, SENIORITY_ADJUST_IN_DAYS, SENIORITY_ADJUST_IN_HOURS