package com.insure.rfq.dto;

import java.util.Date;

import com.fasterxml.jackson.annotation.JsonProperty;

import lombok.Data;

@Data
public class ExpiryDetailsDto {
	@JsonProperty(value = "rfqId")
	private String rfqId;

	//Policy Details
	@JsonProperty(value = "policyNumber")
	private String policyNumber;

	@JsonProperty(value = "startPeriod")
	private Date startPeriod;

	@JsonProperty(value = "endPeriod")
	private Date endPeriod;

	// premium
	@JsonProperty(value = "premiumPaidInception")
	private double premiumPaidInception;

	@JsonProperty(value = "premium")
	private double premium;

	@JsonProperty(value = "additionPremium")
	private double additionPremium;

	@JsonProperty(value = "deletionPremium")
	private double deletionPremium;

	@JsonProperty(value = "policyType")
	private String policyType;

	@JsonProperty(value = "activeYears")
	private int activeYears;

	// member
	@JsonProperty(value = "membersNoInception")
	private int membersNoInception;

	@JsonProperty(value = "additions")
	private int additions;

	@JsonProperty(value = "deletions")
	private int deletions;

	@JsonProperty(value = "totalMembers")
	private int totalMembers;

	// renewal
	@JsonProperty(value = "membersNum")
	private int membersNum;

	@JsonProperty(value = "dependentMember")
	private String dependentMember;

	@JsonProperty(value = "familyDefination")
	private String familyDefination;

	@JsonProperty(value = "familiesNum")
	private int familiesNum;
	
	@JsonProperty(value = "additionalRelationShip")
	private String additionalRelationShip;
	
	@JsonProperty(value = "familyDefinationRevision")
	private String familyDefinationRevision;

	@JsonProperty(value = "createDate")
	private String createDate;

	@JsonProperty(value = "updateDate")
	private String updateDate;

	@JsonProperty(value = "recordStatus")
	private String recordStatus;
}
