package com.insure.rfq.entity;

import java.util.Date;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.Data;

@Entity
@Table(name = "CLAIMDETAILS")
@Data
public class ClaimsDetails {
	@Id
	@GeneratedValue(strategy = GenerationType.AUTO)
	private Long claimId;

	@Column(name = "RFQID")
	private String rfqId;
	@Column(name = "CLAIMPAIDREIMBURSEMENT")
	private double claimPaidReimbursement;
	@Column(name = "CLAIMPAIDCASHLESS")
	private double claimPaidCashless;
	@Column(name = "CLAIMOUTSTANDINGREIMBURSEMENT")
	private double claimOutstandingReimbursement;
	@Column(name = "CLAIMOUTSTANDINGCASHLESS")
	private double claimOutstandingCashless;

	@Column(name = "OPDCLAIMPAIDREIMBURSEMENT")
	private double opdClaimPaidReimbursement;
	@Column(name = "OPDCLAIMPAIDCASHLESS")
	private double opdClaimPaidCashless;
	@Column(name = "OPDCLAIMOUTSTANDINGREIMBURSEMENT")
	private double opdClaimOutstandingReimbursement;
	@Column(name = "OPDCLAIMOUTSTANDINGCASHLESS")
	private double opdClaimOutstandingCashless;

	@Column(name = "CORPORATEBUFFERCLAIMPAIDREIMBURSEMENT")
	private double corporateBufferClaimPaidReimbursement;
	@Column(name = "CORPORATEBUFFERCLAIMPAIDCASHLESS")
	private double corporateBufferClaimPaidCashless;
	@Column(name = "CORPORATEBUFFERCLAIMOUTSTANDINGREIMBURSEMENT")
	private double corporateBufferClaimOutstandingReimbursement;
	@Column(name = "CORPORATEBUFFERCLAIMOUTSTANDINGCASHLESS")
	private double corporateBufferClaimOutstandingCashless;

	@Column(name = "CORPORATEBUFFERAMOUNT")
	private double corporateBufferAmount;
	@Column(name = "PERFAMILYLIMIT")
	private double perFamilyLimit;
	@Column(name = "MAXCASESNO")
	private int maxCasesNo;
	@Column(name = "MAXSUMINSURED")
	private double maxSumInsured;
	
	//Non-GHI products
	@Column(name = "POLICYPERIOD")
	private String policyperiod;
	@Column(name = "PREMIUMPAID")
	private double premiumPaid;
	@Column(name = "TOTALSUMINSURED")
	private double totalSumInsured;
	@Column(name = "CLAIMSNO")
	private int claimsNo;
	@Column(name = "CLAIMEDAMOUNT")
	private double claimedAmount;
	@Column(name = "SETTLEDAMOUNT")
	private double settledAmount;
	@Column(name = "PENDINGAMOUNT")
	private double pendingAmount;

	@Column(name = "CREATEDATE")
	private Date createDate;
	@Column(name = "UPDATEDATE")
	private Date updateDate;
	@Column(name = "RECORDSTATUS")
	private String recordStatus;
}
