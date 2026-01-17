package com.insure.rfq.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import com.insure.rfq.entity.ClientList;

@Repository
public interface ClientListRepository extends JpaRepository<ClientList, Long> {

//	@Query(value = "SELECT SUM(CASE WHEN status LIKE %:status% THEN 1 ELSE 0 END) AS count FROM client_list", nativeQuery = true)
//	Long countApplicationsByStatus(@Param("status") String status);

	@Query(value = "SELECT status, COUNT(*) FROM client_list GROUP BY status", nativeQuery = true)
	List<Object[]> countApplicationsByStatus();
}
