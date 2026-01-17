package com.insure.rfq.entity;

import java.util.Date;

import com.fasterxml.jackson.annotation.JsonBackReference;
import com.fasterxml.jackson.annotation.JsonIgnore;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.SequenceGenerator;
import jakarta.persistence.Table;
import lombok.Data;

@Entity
@Data
@Table(name = "PRODUCT")
public class Product {

	@Id
	@GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "product_sequence_generator")
	@SequenceGenerator(name = "product_sequence_generator", sequenceName = "product_id_sequence", allocationSize = 50, initialValue = 1000)
	@Column(name = "PRODUCTID")
	private Long productId;

	@Column(name = "PRODUCTNAME", length = 100)
	private String productName;

	@ManyToOne
	@JoinColumn(name = "CATEGORYID")
	@JsonIgnore
	private ProductCategory productcategory;

	@ManyToOne
	@JoinColumn(referencedColumnName = "insurerId")
	private InsureList insureCompanyId;

	@Column(name = "STATUS")
	private String status;

	@Column(name = "POLICYTYPE")
	private String policyType;

	@ManyToOne
	@JoinColumn(referencedColumnName = "tpa_id")
	private Tpa tpaId;

	@Column(name = "COVERAGES")
	private int coverages;

	@Column(name = "CREATEDDATE")
	private Date createdDate;

	@Column(name = "UPDATEDDATE")
	private Date updatedDate;

	@ManyToOne
	@JoinColumn(referencedColumnName = "cid")
	@JsonBackReference
	private ClientList clientList;

}
