package com.insure.rfq.entity;

import java.time.LocalDateTime;
import java.util.List;

import com.fasterxml.jackson.annotation.JsonManagedReference;
import com.insure.rfq.login.entity.Location;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Entity
@AllArgsConstructor
@NoArgsConstructor
public class ClientList {

	@Id
	@GeneratedValue(strategy = GenerationType.AUTO)
	private long cid;

	@Column(name = "clientName")
	private String clientName;

	@ManyToOne
	@JoinColumn(referencedColumnName = "locationId")
	private Location locationId;

	@ManyToOne
	@JoinColumn(referencedColumnName = "insurerId")
	private InsureList insureCompanyId;

	private String wellness;

	private String status;

	@Column(name = "POLICYTYPE")
	private String policyType;

	@ManyToOne
	@JoinColumn(referencedColumnName = "tpa_id")
	private Tpa tpaId;

	@OneToMany(mappedBy = "clientList")
	@JsonManagedReference
	private List<ClientListUser> clientListUser;

	@OneToMany(mappedBy = "clientList", cascade = CascadeType.ALL)
	@JsonManagedReference
	private List<Product> product;

	private LocalDateTime createdDate;

	private LocalDateTime updatedDate;

}
