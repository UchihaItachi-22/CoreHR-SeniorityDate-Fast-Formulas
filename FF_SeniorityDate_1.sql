/********************************************************************************
 * Formula Name : Employment Seniority Date Adjustment       *
 * Formula Type : Employment Seniority Date Adjustment                                                *
 * Description  : Seniority Date Eligibility                          *
 * Detail       :                                                               *
 * Version   Author           Date        Description                           *
 * -------  -------------   -----------  ---------------------------            *
 *  1.0      Naveen GM.     10-05-2023    Initial Version                      *
*********************************************************************************/
default for SENIORITY_ADJUST_COMMENT is 'no adjustment' 
default for SENIORITY_ADJUST_IN_DAYS is 0 
default for SENIORITY_ADJUST_IN_HOURS is 0 
default for CUMULATIVE_FLAG is 'N' 
default for SENIORITY_BASIS is 'ORA_PER_SNDT_DAYS' 
default for PREVIOUS_SENIORITY_EXIT_DATE is '1900/01/01 00:00:00' (DATE) 
default for BASE_SENIORITY_DATE is '1900/01/01 00:00:00' (DATE)
DEFAULT FOR PER_ASG_ACTION_CODE IS 'NO_DATA'

INPUTS ARE 
EFFECTIVE_START_DATE (DATE), 
SENIORITY_BASIS (TEXT), 
CUMULATIVE_FLAG (TEXT), 
BASE_SENIORITY_DATE (DATE), 
PREVIOUS_SENIORITY_EXIT_DATE (DATE),
ACTION_CODE (TEXT)
L_ACTION_CODE = ACTION_CODE
L_PERSON_ID = GET_CONTEXT(PERSON_ID,1)
/* Check if the date is passed */ 
EFF_DATE = EFFECTIVE_START_DATE 


if PREVIOUS_SENIORITY_EXIT_DATE WAS DEFAULTED or BASE_SENIORITY_DATE WAS DEFAULTED then (
	log = ESS_LOG_WRITE ('Section 1')
	log = ESS_LOG_WRITE('BASE_SENIORITY_DATE: '||to_char(BASE_SENIORITY_DATE,'YYYY/MM/DD'))
	log = ESS_LOG_WRITE('EFFECTIVE_START_DATE: '||to_char(EFFECTIVE_START_DATE,'YYYY/MM/DD'))
	log = ESS_LOG_WRITE('PREVIOUS_SENIORITY_EXIT_DATE: '||to_char(PREVIOUS_SENIORITY_EXIT_DATE,'YYYY/MM/DD'))
	log = ESS_LOG_WRITE('ACTION_CODE: '||ACTION_CODE)
	log = ESS_LOG_WRITE('PER_ASG_ACTION_CODE: '||CUMULATIVE_FLAG)

    return EFF_DATE, SENIORITY_ADJUST_COMMENT, SENIORITY_ADJUST_IN_DAYS, SENIORITY_ADJUST_IN_HOURS 
) 

if ACTION_CODE='REHIRE' then (
	if SENIORITY_BASIS = 'ORA_PER_SNDT_DAYS' then (
	L_PRE_END_DATE = ADD_DAYS(PREVIOUS_SENIORITY_EXIT_DATE,1)
	SENIORITY_ADJUST_IN_DAYS = DAYS_BETWEEN(EFFECTIVE_START_DATE,L_PRE_END_DATE) 
	SENIORITY_ADJUST_IN_DAYS = SENIORITY_ADJUST_IN_DAYS
	SENIORITY_ADJUST_COMMENT = 'Previous Seniority (' + to_char(SENIORITY_ADJUST_IN_DAYS) + ' days) is retained.' 

	log = ESS_LOG_WRITE ('Section 2')
	log = ESS_LOG_WRITE('BASE_SENIORITY_DATE: '||to_char(BASE_SENIORITY_DATE,'YYYY/MM/DD'))
	log = ESS_LOG_WRITE('EFFECTIVE_START_DATE: '||to_char(EFFECTIVE_START_DATE,'YYYY/MM/DD'))
	log = ESS_LOG_WRITE('PREVIOUS_SENIORITY_EXIT_DATE: '||to_char(PREVIOUS_SENIORITY_EXIT_DATE,'YYYY/MM/DD')) 
	log = ESS_LOG_WRITE('ACTION_CODE: '||ACTION_CODE)
	log = ESS_LOG_WRITE('PER_ASG_ACTION_CODE: '||CUMULATIVE_FLAG)
	log=ESS_LOG_WRITE('Days Adjusted:'||to_char(SENIORITY_ADJUST_IN_DAYS))
	return EFF_DATE, SENIORITY_ADJUST_COMMENT, SENIORITY_ADJUST_IN_DAYS, SENIORITY_ADJUST_IN_HOURS 
)
)


if SENIORITY_BASIS = 'ORA_PER_SNDT_HOURS' then (
    comment = 'TODO' 
) 