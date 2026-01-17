package com.insure.rfq.service.impl;

import java.io.ByteArrayInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

import org.apache.commons.io.IOUtils;
import org.modelmapper.ModelMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.insure.rfq.dto.CoverageDetailsDto;
import com.insure.rfq.entity.CorporateDetailsEntity;
import com.insure.rfq.entity.CoverageDetailsEntity;
import com.insure.rfq.entity.ExpiryPolicyDetails;
import com.insure.rfq.generator.AgeBindingReportPdfGenerator;
import com.insure.rfq.generator.ClaimAnalysisReport;
import com.insure.rfq.generator.CoverageDetailsPdfGenerator;
import com.insure.rfq.generator.IrdaPdfGenerator;
import com.insure.rfq.repository.CorporateDetailsRepository;
import com.insure.rfq.repository.CoverageDetailsRepository;
import com.insure.rfq.repository.EmployeeRepository;
import com.insure.rfq.repository.ExpiryPolicyDetailsRepository;
import com.insure.rfq.service.CorporateDetailsService;
import com.insure.rfq.service.DownloadReportsService;
import com.itextpdf.text.DocumentException;

import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;

@Service
@Slf4j
public class DownloadReportsServiceImpl implements DownloadReportsService {
    @Autowired
    private IrdaPdfGenerator irdaPdfGenerator;
    @Autowired
    private ExpiryPolicyDetailsRepository expiryPolicyDetailsRepository;
    @Autowired
    private EmployeeRepository employeeRepository;
    @Autowired
    private CoverageDetailsRepository cdEBRepo;
    @Autowired
    private CorporateDetailsRepository corporateDetailsRepo;
    @Autowired
    private CoverageDetailsPdfGenerator coverageDetailsPdfGenerator;
    @Autowired
    private ModelMapper modelMapper;
    @Autowired
    private CoverageDetailsRepository coverageDetailsRepository;
    @Autowired
    private AgeBindingReportPdfGenerator ageBindingReportPdfGenerator;
    @Autowired
    private CoverageDetailsServiceImpl coverageDetailsServiceImpl;

    @Autowired
    private CorporateDetailsService corporateDetailsService;

    @Autowired
    private ClaimAnalysisReport claimAnalysisReport;

    @Override
    public void downloadPdfAsZip(HttpServletResponse response, String rfqId) {
        List<byte[]> pdfFiles = new ArrayList<>();
        List<byte[]> pdfFilesXls = new ArrayList<>();

        Optional<CoverageDetailsEntity> coverageDetails = coverageDetailsRepository.findByRfqId(rfqId);
        Optional<CorporateDetailsEntity> corporateDetailsEntity = corporateDetailsRepo.findByRfqId(rfqId);
        CoverageDetailsEntity coverageDetails1 = cdEBRepo.findByRfqId(rfqId).orElse(null);
        List<String> employeeRelations = employeeRepository.findAllRelationShipByRfqId(rfqId);

        if (!corporateDetailsEntity.isEmpty()) {
            Optional<ExpiryPolicyDetails> findByrfqId = expiryPolicyDetailsRepository.findByrfqId(rfqId);
            ExpiryPolicyDetails expiryDetails = findByrfqId.orElse(null);

            try {
                byte[] ageBindingReportPdf = ageBindingReportPdfGenerator
                        .generatePdf(modelMapper.map(coverageDetails.orElse(null), CoverageDetailsDto.class));
                byte[] coverageDetailsPdf = coverageDetailsPdfGenerator.generateCoverageDetails(rfqId);
                byte[] irdaPdf = irdaPdfGenerator.generateEmployeeDataReport(corporateDetailsEntity.get(),
                        expiryDetails, coverageDetails1, employeeRelations);

                byte[] mandateLetter2 = coverageDetailsServiceImpl.downloadMandateLetter(rfqId);

                byte[] downloadClaimMISC = coverageDetailsServiceImpl.downloadClaimMISC(rfqId);

                byte[] clamisAnalysis = claimAnalysisReport.generatePdf(rfqId);

                byte[] employeeDataXls = corporateDetailsService.getEmployeeData(rfqId);

                if (ageBindingReportPdf.length > 0) {
                    pdfFiles.add(ageBindingReportPdf);
                }
                if (coverageDetailsPdf.length > 0) {
                    pdfFiles.add(coverageDetailsPdf);
                }
                if (irdaPdf.length > 0) {
                    pdfFiles.add(irdaPdf);
                }
                if (mandateLetter2.length > 0) {
                    pdfFiles.add(mandateLetter2);
                }
                if (employeeDataXls.length > 0) {
                    pdfFilesXls.add(employeeDataXls);
                }
                if (downloadClaimMISC.length > 0) {
                    pdfFilesXls.add(downloadClaimMISC);
                }
                if (clamisAnalysis.length > 0) {
                    pdfFiles.add(clamisAnalysis);
                }
            } catch (IOException | DocumentException e) {
                log.error("Error generating PDF files", e);
            }

            if (!pdfFiles.isEmpty()) {
                try {
                    File zipFile = File.createTempFile("specifiedPdfFiles", ".zip");
                    try (FileOutputStream fos = new FileOutputStream(zipFile);
                            ZipOutputStream zos = new ZipOutputStream(fos)) {

                        String[] entryNames = { "ageBindingReport.pdf", "coverageDetailsSummary.pdf", "irdaReport.pdf",
                                "mandateLetter.pdf", "employeeData.xlsx", "claimMISC.xlsx", "clamisAnalysis.pdf" };
                        for (int i = 0; i < pdfFiles.size(); i++) {
                            addBytesToZip(pdfFiles.get(i), entryNames[i], zos);
                        }
                        for (int i = 0; i < pdfFilesXls.size(); i++) {
                            addBytesToZipXls(pdfFilesXls.get(i), entryNames[pdfFiles.size() + i], zos);
                        }
                    }

                    try (FileInputStream fis = new FileInputStream(zipFile);
                            OutputStream os = response.getOutputStream()) {
                        response.setHeader("Content-Disposition", "attachment; filename=downloadReports.zip");
                        response.setContentType("application/zip");
                        IOUtils.copy(fis, os);
                        os.flush();
                    }

                    zipFile.delete();
                } catch (IOException e) {
                    log.error("Error creating or writing to the zip file", e);
                }
            }
        }
    }

    private static void addBytesToZip(byte[] data, String entryName, ZipOutputStream zos) throws IOException {
        try (ByteArrayInputStream bis = new ByteArrayInputStream(data)) {
            ZipEntry zipEntry = new ZipEntry(entryName + ".pdf");
            zos.putNextEntry(zipEntry);

            byte[] bytes = new byte[1024];
            int length;
            while ((length = bis.read(bytes)) >= 0) {
                zos.write(bytes, 0, length);
            }

            zos.closeEntry();
        }
    }

    private static void addBytesToZipXls(byte[] data, String entryName, ZipOutputStream zos) throws IOException {
        try (ByteArrayInputStream bis = new ByteArrayInputStream(data)) {
            ZipEntry zipEntry = new ZipEntry(entryName + ".xlsx");
            zos.putNextEntry(zipEntry);

            byte[] bytes = new byte[1024];
            int length;
            while ((length = bis.read(bytes)) >= 0) {
                zos.write(bytes, 0, length);
            }

            zos.closeEntry();
        }
    }
}