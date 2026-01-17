package com.insure.rfq.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

import lombok.Data;

@Data
public class ClaimDetailsDto {

	@JsonProperty(value = "rfqId")
	private String rfqId;
	@JsonProperty(value = "claimPaidReimbursement")
	private double claimPaidReimbursement;
	@JsonProperty(value = "claimPaidCashless")
	private double claimPaidCashless;
	@JsonProperty(value = "claimOutstandingReimbursement")
	private double claimOutstandingReimbursement;
	@JsonProperty(value = "claimOutstandingCashless")
	private double claimOutstandingCashless;

	@JsonProperty(value = "opdClaimPaidReimbursement")
	private double opdClaimPaidReimbursement;
	@JsonProperty(value = "opdClaimPaidCashless")
	private double opdClaimPaidCashless;
	@JsonProperty(value = "opdClaimOutstandingReimbursement")
	private double opdClaimOutstandingReimbursement;
	@JsonProperty(value = "opdClaimOutstandingCashless")
	private double opdClaimOutstandingCashless;

	@JsonProperty(value = "corporateBufferClaimPaidReimbursement")
	private double corporateBufferClaimPaidReimbursement;
	@JsonProperty(value = "corporateBufferClaimPaidCashless")
	private double corporateBufferClaimPaidCashless;
	@JsonProperty(value = "corporateBufferClaimOutstandingReimbursement")
	private double corporateBufferClaimOutstandingReimbursement;
	@JsonProperty(value = "corporateBufferClaimOutstandingCashless")
	private double corporateBufferClaimOutstandingCashless;

	@JsonProperty(value = "corporateBufferAmount")
	private double corporateBufferAmount;
	@JsonProperty(value = "perFamilyLimit")
	private double perFamilyLimit;
	@JsonProperty(value = "maxCasesNo")
	private int maxCasesNo;
	@JsonProperty(value = "maxSumInsured")
	private double maxSumInsured;

	// Non-GHI products
	@JsonProperty(value = "policyPeriod")
	private String policyPeriod;
	@JsonProperty(value = "premiumPaid")
	private double premiumPaid;
	@JsonProperty(value = "totalSumInsured")
	private double totalSumInsured;
	@JsonProperty(value = "claimsNo")
	private int claimsNo;
	@JsonProperty(value = "claimedAmount")
	private double claimedAmount;
	@JsonProperty(value = "settledAmount")
	private double settledAmount;
	@JsonProperty(value = "pendingAmount")
	private double pendingAmount;

//	@JsonProperty(value = "createDate")
	private String createDate;
//	@JsonProperty(value = "updateDate")
	private String updateDate;
	@JsonProperty(value = "recordStatus")
	private String recordStatus;
}
