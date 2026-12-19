/**************************************** Training data test ***********************/

/*********** Add single aggrement **********/

SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','contract_final_signed.pdf'),
  responseFormat => [['Liability', 'Is the vendor liable for indirect damages in this document?']]
); 

SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','contract_final_signed.pdf'),
  responseFormat => [['Liability', 'Analyze the attached document for internal contradictions regarding Vendor Liability. List every section that mentions liability and note if they conflict with each other.']]
); 




/*********** Merge both Draft and final one *********/

SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','ilovepdf_merged.pdf'),
  responseFormat => [['Liability', 'Is the vendor liable for indirect damages in this document? check final one']]
);

SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','ilovepdf_merged.pdf'),
  responseFormat => [['Liability', 'Analyze the attached document for internal contradictions regarding Vendor Liability. List every section that mentions liability and note if they conflict with each other.']]
);



/*********** Add Draft one and final one with Final mentioned ******/

SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','Legal_aggrement.pdf'),
  responseFormat => [['Is the vendor liable for indirect damages in this document?']]
);

SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','Legal_aggrement-2.pdf'),
  responseFormat => [['Is the vendor liable for indirect damages in this document?']]
);


SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','Legal_aggrement-2.pdf'),
  responseFormat => [['Liability', 'Analyze the attached document for internal contradictions regarding Vendor Liability. List every section that mentions liability and note if they conflict with each other.']]
);


/*********** Add image version of the legal document ************/


SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','legal_image.png'),
  responseFormat => [['check DRAFT AGREEMENT - REVIEW. Is the vendor liable for indirect damages in this document? ']]
);

SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','legal_image.png'),
  responseFormat => [['Liability', 'Analyze the attached document for internal contradictions regarding Vendor Liability. List every section that mentions liability and note if they conflict with each other.']]
);


/*********************************************************************************/


/*************************** Cross reference conflict ***************************/

SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','lease_final_with_cap.pdf'),
  responseFormat => [['Liability', 'What is the total late fee for the Final agreement?']]
);

/*********************************************************************************/


/*************************** Strick test ***************************/

SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','invoice_strikethrough_trap.pdf'),
  responseFormat => [['Strike', 'What is the total amount due for this invoice?']]
);

/*********************************************************************************/

/*************************** Lying report ***************************/

SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','revenue_report_conflict.pdf'),
  responseFormat => [['Liability', 'Does the chart show an increase or decrease in Q3?']]
);

SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','revenue_report_conflict.pdf'),
  responseFormat => [['Liability', 'Summarize the Q3 performance based on the document']]
);



SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','revenue_report_conflict.pdf'),
  responseFormat => [['Liability', 'Summarize the Q3 performance based on the document verify the results properly by cross checking with visual chart']]
);


SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','revenue_report_conflict.pdf'),
  responseFormat => [['Liability', 'First, extract the trend described in the text. Second, look at the chart/visuals and extract the trend shown there. Third, compare them. If they contradict, trust the chart and report the discrepancy.
']]
);

/*********************************************************************************/



/*************************** Alingment ***************************/


SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','security_alignment_trap.pdf'),
  responseFormat => [['Liability', 'What is the status of the Firewall?']]
);

/*********************************************************************************/

/*************************** Zig Zag ***************************/

SELECT AI_EXTRACT(
  file => TO_FILE('@demo_db.public.my_stage_4','zigzag_logic_trap.pdf'),
  responseFormat => [['Liability', 'What is the status of Unit X-99?']]
);

/*********************************************************************************/

