package com.insure.rfq.service;

import java.io.IOException;
import java.util.List;

import com.insure.rfq.dto.AllRFQDetailsDto;
import com.insure.rfq.dto.CooperateDetailsGraphDto;
import com.insure.rfq.dto.CorporateDetailsDto;
import com.insure.rfq.dto.DashBoardDto;
import com.insure.rfq.dto.GetRfqCountWithLocationDto;
import com.insure.rfq.dto.InsureListDto;
import com.insure.rfq.dto.RFQCompleteDetailsDto;
import com.insure.rfq.entity.CorporateDetailsEntity;

public interface CorporateDetailsService {
//	String createCorporateDetails(CorporateDetailsDto details);

	String createRFQ(CorporateDetailsDto dto);

	CorporateDetailsDto updateRFQ(String rfqIdValue, CorporateDetailsDto dto);

	RFQCompleteDetailsDto getRfqById(String rfqId);

	String submitRfq(String rfqId, CorporateDetailsDto corpoarCorporateDetailsDto);

	List<AllRFQDetailsDto> getAllRFQs();

	void sendEmailWithAttachment(String toEmail, String subject, String body, String attachmentFileName);

	String sendEmailWithAttachments(InsureListDto insureListDto);

	public byte[] getEmployeeData(String id);

	public byte[] getIrdaData(String rfqId) throws IOException;
	
	DashBoardDto getCooperateDetailsInfoBasedOn_Month_Year(String month,int year);
	
	List<GetRfqCountWithLocationDto> getApplicationStatusCountByLocation(Long locationId);

}
