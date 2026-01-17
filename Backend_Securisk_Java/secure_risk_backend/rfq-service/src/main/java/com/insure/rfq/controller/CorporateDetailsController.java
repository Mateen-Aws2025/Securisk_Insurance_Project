package com.insure.rfq.controller;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Comparator;
import java.util.List;
import java.util.stream.Collectors;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.insure.rfq.dto.AllRFQDetailsDto;
import com.insure.rfq.dto.CorporateDetailsDto;
import com.insure.rfq.dto.DashBoardDto;
import com.insure.rfq.dto.EmailRequest;
import com.insure.rfq.dto.GetRfqCountWithLocationDto;
import com.insure.rfq.dto.RFQCompleteDetailsDto;
import com.insure.rfq.repository.CorporateDetailsRepository;
import com.insure.rfq.service.CorporateDetailsService;
import com.insure.rfq.service.impl.EmailService;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/rfq/corporateDetails")
@CrossOrigin(origins = "*")
public class CorporateDetailsController {
    @Autowired
    CorporateDetailsService corporateDetailsService;
    @Autowired
    private EmailService emailService;
    @Autowired
    private CorporateDetailsRepository corporateDetailsRepository;

    @PostMapping("/createCorporateDetails")
    public ResponseEntity<String> createCpIp(@Valid @RequestBody CorporateDetailsDto details) {
        String rfqId = corporateDetailsService.createRFQ(details);
        return new ResponseEntity<>(rfqId, HttpStatus.CREATED);
    }

    @GetMapping("/getRfqById")
    public RFQCompleteDetailsDto getRfqById(@RequestParam String rfqId) {
        return corporateDetailsService.getRfqById(rfqId);
    }

    @GetMapping("/allRfq")
    public List<AllRFQDetailsDto> allRfq() {
        return corporateDetailsService.getAllRFQs();
    }

    @PatchMapping("/sendRFQ/{rfqId}")
    public ResponseEntity<String> sendRFQ(@PathVariable("rfqId") String rfqId,
                                          @RequestBody CorporateDetailsDto corporateDetailsDto) {
        String sendRFQmsg = corporateDetailsService.submitRfq(rfqId, corporateDetailsDto);
        return new ResponseEntity<>(sendRFQmsg, HttpStatus.OK);
    }

    @PutMapping("/updateRFQ")
    public ResponseEntity<CorporateDetailsDto> createCpIp(@Valid @RequestParam String rfqIdValue,
                                                          @Valid @RequestBody CorporateDetailsDto details) {
        CorporateDetailsDto corporateDetailsDto = corporateDetailsService.updateRFQ(rfqIdValue, details);
        return new ResponseEntity<>(corporateDetailsDto, HttpStatus.OK);
    }

    @GetMapping("/send")
    public String sendEmailWithAttachment() {
        String toEmail = "viswanadh.chinnam@ojas-it.com";
        String subject = "PDF Attachment Test";
        String body = "Please find the attached PDF file.";

        // Assuming your PDF file is in the resources directory
        String attachmentFileName = "example.pdf";

        corporateDetailsService.sendEmailWithAttachment(toEmail, subject, body, attachmentFileName);
        return "Email sent successfully!";
    }

    @PostMapping("/send-email")
    public ResponseEntity<String> sendEmail(@RequestBody EmailRequest emailRequest) {
        try {
            emailService.sendEmailWithAttachment(emailRequest);
            return ResponseEntity.ok("Email sent with attachment!");
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("Failed to send email with attachment.");
        }
    }

    //	@GetMapping("/getCountRfq/{status}")
//	public Long getRfqCountByCount(@PathVariable("status") String status) {
//		return corporateDetailsRepository.countApplicationsByStatus(status);
//
//	}
    @GetMapping("/getdashboardrfqCount")
    public List<Object[]> getRfqCounts() {
        List<Object[]> results = corporateDetailsRepository.countApplicationsByStatus();
        return results;
    }

    @GetMapping("/getdashboardrfqmonthCount")
    public List<Object[]> getRfqmonthCounts() {
        List<Object[]> results = corporateDetailsRepository.monthcountApplicationsByStatus();
        return results;
    }

    @GetMapping("/getDashboardRfqMonthYearCount")
    public ResponseEntity<DashBoardDto> getAllDashBoardDetailsBasedOnMonthAndYear(@RequestParam String month,
                                                                                  @RequestParam int year) throws Exception {

        return new ResponseEntity<>(corporateDetailsService.getCooperateDetailsInfoBasedOn_Month_Year(month, year),
                HttpStatus.OK);
    }

    @GetMapping("/getdashboardCountBasedOnLocation/{location}")
    @ResponseStatus(value = HttpStatus.OK)
    public List<GetRfqCountWithLocationDto> getdashboardCountBasedOnLocation(@PathVariable("location") Long location) {
        return corporateDetailsService.getApplicationStatusCountByLocation(location);
    }
}
