package com.insure.rfq.controller;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.Iterator;

import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.core.io.InputStreamResource;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.insure.rfq.generator.CoverageDetailsPdfGenerator;
import com.insure.rfq.generator.RFQReportPDfGenerator;
import com.insure.rfq.repository.EmployeeRepository;
import com.insure.rfq.service.CorporateDetailsService;

@RestController
@RequestMapping("/rfq/download")
@CrossOrigin(value = { "*" })
public class DownloadController {
	@Autowired
	private RFQReportPDfGenerator pDfGenerator;

	@Autowired
	private CoverageDetailsPdfGenerator coverageDetailsPdfGenerator;
	@Autowired
	private EmployeeRepository employeeRepository;
	@Autowired
	private CorporateDetailsService service;

	@GetMapping("/pdf/{id}")
	public ResponseEntity<byte[]> downloadPdf(@PathVariable String id) {
		byte[] generatePdf = pDfGenerator.generatePdf(id);
		HttpHeaders headers = new HttpHeaders();
		headers.add(HttpHeaders.CONTENT_DISPOSITION, " attachment;filename:data.pdf");
		return ResponseEntity.ok().headers(headers).contentType(MediaType.APPLICATION_PDF).body(generatePdf);

	}

	@GetMapping("/coveragePdf/{rfqId}")
	public ResponseEntity<byte[]> downloadCoveragePdf(@PathVariable String rfqId) throws IOException {
		byte[] generatePdf = coverageDetailsPdfGenerator.generateCoverageDetails(rfqId);
		HttpHeaders headers = new HttpHeaders();
		headers.add(HttpHeaders.CONTENT_DISPOSITION, " attachment;filename:data.pdf");
		return ResponseEntity.ok().headers(headers).contentType(MediaType.APPLICATION_PDF).body(generatePdf);
	}

	@GetMapping("/employeeData")
	public ResponseEntity<Resource> downloadEmpDataPdf(@RequestParam String id) {
		
		byte[] downloadClaimMisc = service.getEmployeeData(id);
		ByteArrayResource resource = new ByteArrayResource(downloadClaimMisc);
		
		HttpHeaders headers = new HttpHeaders();
		headers.setContentType(MediaType.APPLICATION_OCTET_STREAM);
		headers.add(HttpHeaders.CONTENT_DISPOSITION, " attachment;filename:empdata.xlsx");
		return ResponseEntity.ok()
                .headers(headers)
                .contentLength(downloadClaimMisc.length)
                .body(resource);
	}

	@GetMapping("/irda")
	public ResponseEntity<byte[]> downloadIrdaPdf(@RequestParam String rfqId) throws IOException {
		byte[] irdaData = service.getIrdaData(rfqId);
		HttpHeaders headers = new HttpHeaders();
		headers.add(HttpHeaders.CONTENT_DISPOSITION, " attachment;filename:empdata.pdf");
		return ResponseEntity.ok().headers(headers).contentType(MediaType.APPLICATION_PDF).body(irdaData);
	}
}
