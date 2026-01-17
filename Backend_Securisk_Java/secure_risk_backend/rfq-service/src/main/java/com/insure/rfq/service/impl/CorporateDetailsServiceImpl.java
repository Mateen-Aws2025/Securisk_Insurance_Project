package com.insure.rfq.service.impl;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.time.LocalDateTime;
import java.time.Month;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.Date;
import java.util.LinkedList;
import java.util.List;
import java.util.Objects;
import java.util.Optional;
import java.util.Properties;
import java.util.Set;
import java.util.stream.Collectors;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.ClassPathResource;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;

import com.insure.rfq.dto.AllRFQDetailsDto;
import com.insure.rfq.dto.CooperateDetailsGraphDto;
import com.insure.rfq.dto.CorporateDetailsDto;
import com.insure.rfq.dto.CoverageDetailsDto;
import com.insure.rfq.dto.DashBoardDto;
import com.insure.rfq.dto.GetRfqCountWithLocationDto;
import com.insure.rfq.dto.InsureListDto;
import com.insure.rfq.dto.PolicyTermsChildDto;
import com.insure.rfq.dto.PolicyTermsDto;
import com.insure.rfq.dto.RFQCompleteDetailsDto;
import com.insure.rfq.entity.CorporateDetailsEntity;
import com.insure.rfq.entity.CoverageDetailsEntity;
import com.insure.rfq.entity.EmployeeDepedentDetailsEntity;
import com.insure.rfq.entity.ExpiryPolicyDetails;
import com.insure.rfq.entity.PolicyTermsEntity;
import com.insure.rfq.entity.Product;
import com.insure.rfq.entity.ProductCategory;
import com.insure.rfq.generator.EmployeeDataReportPdfGenerator;
import com.insure.rfq.generator.IrdaPdfGenerator;
import com.insure.rfq.login.entity.Location;
import com.insure.rfq.login.repository.LocationRepository;
import com.insure.rfq.repository.CorporateDetailsRepository;
import com.insure.rfq.repository.CoverageDetailsRepository;
import com.insure.rfq.repository.EmpDependentRepository;
import com.insure.rfq.repository.EmployeeRepository;
import com.insure.rfq.repository.ExpiryPolicyDetailsRepository;
import com.insure.rfq.repository.PolicyTermsRepository;
import com.insure.rfq.repository.ProductCategoryRepository;
import com.insure.rfq.repository.ProductRepository;
import com.insure.rfq.service.CorporateDetailsService;

import jakarta.activation.DataHandler;
import jakarta.activation.DataSource;
import jakarta.activation.FileDataSource;
import jakarta.mail.Authenticator;
import jakarta.mail.MessagingException;
import jakarta.mail.Multipart;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeBodyPart;
import jakarta.mail.internet.MimeMessage;
import jakarta.mail.internet.MimeMultipart;
import lombok.extern.slf4j.Slf4j;

@Service
@Slf4j
public class CorporateDetailsServiceImpl implements CorporateDetailsService {
    @Value("${spring.mail.host}")
    private String host;
    @Value("${spring.mail.username}")
    private String username;
    @Value("${spring.mail.password}")
    private String password;
    @Value("${spring.mail.port}")
    private int port;
    @Value("${spring.mail.properties.mail.smtp.auth}")
    private String smtpAuth;
    @Value("${spring.mail.properties.mail.smtp.starttls.enable}")
    private String starttls;
    @Autowired
    private CorporateDetailsRepository corporateDetailsRepo;
    @Value("${file.path.corporatepath}")
    private String emailUrl;
    @Autowired
    private ProductCategoryRepository prodCategoryRepo;
    @Autowired
    private ProductRepository prodRepo;
    @Autowired
    private CoverageDetailsRepository coverageDetailsRepo;
    @Autowired
    private PolicyTermsRepository policyTermsRepo;
    @Autowired
    private ExpiryPolicyDetailsRepository expiryPolicyDetailsRepository;
    @Autowired
    private EmpDependentRepository empDepRepo;
    @Autowired
    private LocationRepository locationRepository;

    @Autowired
    private EmployeeRepository employeeRepository;

    @Autowired
    private IrdaPdfGenerator irda;

    private static final JavaMailSender mailSender = null;

    @Override
    public String createRFQ(CorporateDetailsDto details) {
        CorporateDetailsEntity cd = new CorporateDetailsEntity();
        // policy details
        cd.setPolicyType(details.getPolicyType());
        cd.setProductId(details.getProductId());
        cd.setProdCategoryId(details.getProdCategoryId());
        // Corporate Details
        cd.setInsuredName(details.getInsuredName());
        cd.setAddress(details.getAddress());
        cd.setNob(details.getNob());
        cd.setContactName(details.getContactName());
        cd.setEmail(details.getEmail());
        cd.setPhNo(details.getPhNo());

        // Intermediary Details
        cd.setIntermediaryName(details.getIntermediaryName());
        cd.setIntermediaryContactName(details.getIntermediaryContactName());
        cd.setIntermediaryEmail(details.getIntermediaryEmail());
        cd.setIntermediaryPhNo(details.getIntermediaryPhNo());

        // TPA Details
        cd.setTpaName(details.getTpaName());
        cd.setTpaContactName(details.getTpaContactName());
        cd.setTpaEmail(details.getTpaEmail());
        cd.setTpaPhNo(details.getTpaPhNo());

        cd.setCreateDate(new SimpleDateFormat("dd-MM-yyyy HH:mm:ss").format(new Date()));
        cd.setAppStatus("Pending");
        cd.setRecordStatus("ACTIVE");
        if (details.getLocation() != null) {
            Optional<Location> location = locationRepository.findById(Long.parseLong(details.getLocation()));
            cd.setLocation(location.get());
        }

        return corporateDetailsRepo.save(cd).getRfqId();
    }

    @Override
    public RFQCompleteDetailsDto getRfqById(String rfqId) {

        RFQCompleteDetailsDto rfqCompleteDetailsDto = new RFQCompleteDetailsDto();

        Optional<CorporateDetailsEntity> corporateDetails = corporateDetailsRepo.findByRfqId(rfqId);
        if (corporateDetails.isPresent()) {
            CorporateDetailsEntity corporateDetailsEntity = corporateDetails.get();
            CorporateDetailsDto corporateDetailsDto = new CorporateDetailsDto();

            corporateDetailsDto.setPolicyType(corporateDetailsEntity.getPolicyType());
            corporateDetailsDto.setProdCategoryId(corporateDetailsEntity.getProdCategoryId());
            corporateDetailsDto.setProductId(corporateDetailsEntity.getProductId());
            corporateDetailsDto.setRfqId(corporateDetailsEntity.getRfqId());

            corporateDetailsDto.setAddress(corporateDetailsEntity.getAddress());
            corporateDetailsDto.setContactName(corporateDetailsEntity.getContactName());
            corporateDetailsDto.setEmail(corporateDetailsEntity.getEmail());
            corporateDetailsDto.setNob(corporateDetailsEntity.getNob());
            corporateDetailsDto.setPhNo(corporateDetailsEntity.getPhNo());

            corporateDetailsDto.setInsuredName(corporateDetailsEntity.getInsuredName());
            corporateDetailsDto.setIntermediaryContactName(corporateDetailsEntity.getIntermediaryContactName());
            corporateDetailsDto.setIntermediaryEmail(corporateDetailsEntity.getIntermediaryEmail());
            corporateDetailsDto.setIntermediaryName(corporateDetailsEntity.getIntermediaryName());
            corporateDetailsDto.setIntermediaryPhNo(corporateDetailsEntity.getIntermediaryPhNo());

            corporateDetailsDto.setTpaContactName(corporateDetailsEntity.getTpaContactName());
            corporateDetailsDto.setTpaEmail(corporateDetailsEntity.getTpaEmail());
            corporateDetailsDto.setTpaName(corporateDetailsEntity.getTpaName());
            corporateDetailsDto.setTpaPhNo(corporateDetailsEntity.getTpaPhNo());

            corporateDetailsDto.setAppStatus(corporateDetailsEntity.getAppStatus());
            corporateDetailsDto.setRecordStatus(corporateDetailsEntity.getRecordStatus());
            corporateDetailsDto.setCreateDate(corporateDetailsEntity.getCreateDate());
            corporateDetailsDto.setUpdateDate(corporateDetailsEntity.getUpdateDate());
            if (corporateDetailsEntity.getLocation() != null) {
                corporateDetailsDto.setLocation(corporateDetailsEntity.getLocation().getLocationName());
            } else {
                corporateDetailsDto.setLocation(null);
            }
            rfqCompleteDetailsDto.setCorporateDetails(corporateDetailsDto);
        }

        Optional<CoverageDetailsEntity> coverages = coverageDetailsRepo.findByRfqId(rfqId);
        if (coverages.isPresent()) {
            CoverageDetailsDto coverageDetails = new CoverageDetailsDto();
            CoverageDetailsEntity coverageDetailsEntity = coverages.get();
            coverageDetails.setRfqId(coverageDetailsEntity.getRfqId());
            coverageDetails.setEmpData(coverageDetailsEntity.isEmpData());
            coverageDetails.setFamilyDefication13(coverageDetailsEntity.isFamilyDefication13());
            coverageDetails.setFamilyDefication13Amount(coverageDetailsEntity.getFamilyDefication13Amount());
            coverageDetails.setFamilyDefication15(coverageDetailsEntity.isFamilyDefication13());
            coverageDetails.setFamilyDefication15Amount(coverageDetailsEntity.getFamilyDefication15Amount());
            coverageDetails.setFamilyDeficationParents(coverageDetailsEntity.isFamilyDeficationParents());
            coverageDetails.setFamilyDeficationParentsAmount(coverageDetailsEntity.getFamilyDeficationParentsAmount());
            coverageDetails.setPolicyType(coverageDetailsEntity.getPolicyType());
            coverageDetails.setSumInsured(coverageDetailsEntity.getSumInsured());

            coverageDetails.setCreateDate(coverageDetailsEntity.getCreateDate());
            coverageDetails.setUpdateDate(coverageDetailsEntity.getUpdateDate());
            coverageDetails.setRecordStatus(coverageDetailsEntity.getRecordStatus());
            rfqCompleteDetailsDto.setCoverageDetails(coverageDetails);
        }

        List<PolicyTermsChildDto> policyTermChild = new ArrayList<>();
        List<PolicyTermsDto> policyTermsDetailsDto = new ArrayList<>();
        Optional<List<PolicyTermsEntity>> policyTermsDetails = policyTermsRepo.findByRfqId(rfqId);
        if (policyTermsDetails.isPresent()) {
            List<PolicyTermsEntity> policyTerms = policyTermsDetails.get();
            policyTerms.stream().forEach(j -> {
                PolicyTermsDto policyTermsDto = new PolicyTermsDto();
                policyTermsDto.setCreateDate(j.getCreateDate());
                PolicyTermsChildDto policyTermsChildDto = new PolicyTermsChildDto();
                policyTermsChildDto.setPolicyTermId(j.getId());
                policyTermsChildDto.setCoverageName(j.getCoverageName());
                policyTermsChildDto.setRemark(j.getRemark());
                policyTermChild.add(policyTermsChildDto);
                policyTermsDto.setPolicyDetails(policyTermChild);
                policyTermsDto.setRecordStatus(j.getRecordStatus());
                policyTermsDto.setRfqId(j.getRfqId());
                policyTermsDto.setUpdateDate(j.getUpdateDate());
                policyTermsDetailsDto.add(policyTermsDto);
                rfqCompleteDetailsDto.setPolicyTerms(policyTermsDetailsDto);
            });
        }

        return rfqCompleteDetailsDto;
    }

    @Override
    public String submitRfq(String rfqId, CorporateDetailsDto corporateDetailsDto) {
        if (rfqId != null || corporateDetailsDto != null) {
            Optional<CorporateDetailsEntity> findByrfqId = corporateDetailsRepo.findByRfqId(rfqId);
            log.info("findByrfqId {findByrfqId}");
            if (findByrfqId.isPresent()) {
                CorporateDetailsEntity corporateDetails = findByrfqId.get();
                if (corporateDetails.getRfqId().equals(rfqId)) {

                    if (corporateDetailsDto.getPolicyType() != null) {
                        corporateDetails.setPolicyType(corporateDetailsDto.getPolicyType());
                    }
                    if (corporateDetailsDto.getProdCategoryId() != null) {
                        corporateDetails.setProdCategoryId(corporateDetailsDto.getProdCategoryId());
                    }
                    if (corporateDetailsDto.getCreateDate() != null) {
                        corporateDetails.setCreateDate(new SimpleDateFormat("yyyy-MM-dd").format(new Date()));
                    }
                    if (corporateDetailsDto.getAppStatus() != null) {
                        corporateDetails.setAppStatus(corporateDetailsDto.getAppStatus());
                    }
                    if (corporateDetailsDto.getProductId() != null) {
                        corporateDetails.setProductId(corporateDetailsDto.getProductId());
                    }
                    if (corporateDetailsDto.getRecordStatus() != null) {
                        corporateDetails.setRecordStatus(corporateDetailsDto.getRecordStatus());
                    }
                    corporateDetailsRepo.save(corporateDetails);
                    return "RFQ Submitted Successfully";
                }
            }
        }
        return null;
    }

    @Override
    public List<AllRFQDetailsDto> getAllRFQs() {
        List<CorporateDetailsEntity> findAll = corporateDetailsRepo.findAll();
        List<AllRFQDetailsDto> rfqDtoList = new ArrayList<>();
        for (CorporateDetailsEntity corporateDetailsEntity : findAll) {
            AllRFQDetailsDto dto = new AllRFQDetailsDto();
            dto.setRfqId(corporateDetailsEntity.getRfqId());
            dto.setAppStatus(corporateDetailsEntity.getAppStatus());
            dto.setCreateDate(corporateDetailsEntity.getCreateDate());
            dto.setPolicyType(corporateDetailsEntity.getPolicyType());

            dto.setEmail(corporateDetailsEntity.getEmail());
            dto.setInsurerName(corporateDetailsEntity.getInsuredName());
            dto.setNob(corporateDetailsEntity.getNob());
            dto.setPhNo(corporateDetailsEntity.getPhNo());

            ProductCategory productCategory = prodCategoryRepo
                    .findBycategoryId(corporateDetailsEntity.getProdCategoryId());
            if (Long.compare(productCategory.getCategoryId(), corporateDetailsEntity.getProdCategoryId()) == 0) {
                dto.setProductCategory(productCategory.getCategoryName());
            }
            Optional<Product> product = prodRepo.findByProductId(corporateDetailsEntity.getProductId());
            if (Long.compare(product.get().getProductId(), corporateDetailsEntity.getProductId()) == 0) {
                dto.setProduct(product.get().getProductName());
            }
            policyTermsRepo.findAll().stream().forEach(i -> dto.setPolicyId(i.getId().toString()));


            rfqDtoList.add(dto);


        }
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm:ss");
        List<AllRFQDetailsDto> collectAllRfq = rfqDtoList.parallelStream().filter(i -> i.getCreateDate() != null)
                .sorted(Comparator.comparing(dto1 -> LocalDateTime.parse(dto1.getCreateDate(), formatter),
                        Comparator.reverseOrder()))
                .collect(Collectors.toList());


        // Formatter for input date
        DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm:ss");
        // Formatter for output date
        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

        // Create a new list with formatted createDate
        List<AllRFQDetailsDto> formattedList = collectAllRfq.stream()
                .map(dto -> {
                    // Parse the input date
                    LocalDateTime dateTime = LocalDateTime.parse(dto.getCreateDate(), inputFormatter);
                    // Format the date into "dd-MM-yyyy"
                    String formattedDate = dateTime.format(outputFormatter);
                    // Create a new AllRFQDetailsDto with the formatted date
                    return new AllRFQDetailsDto(dto.getRfqId(), dto.getProduct(), dto.getProductCategory(),
                            dto.getPolicyType(), dto.getInsurerName(), dto.getNob(), dto.getPhNo(), dto.getEmail(),
                            dto.getPolicyId(), dto.getAppStatus(), formattedDate);
                })
                .collect(Collectors.toList());

        return formattedList;
    }

    @Override
    public CorporateDetailsDto updateRFQ(String rfqIdValue, CorporateDetailsDto corporateDetailsDto) {
        CorporateDetailsEntity corporateDetailsEntity = new CorporateDetailsEntity();
        log.info("rfqIdValue From Update Corporate :: " + rfqIdValue);
        log.info("corporateDetails From Update Corporate :: " + corporateDetailsDto);
        Optional<CorporateDetailsEntity> corporateDetails = corporateDetailsRepo.findByRfqId(rfqIdValue);
        if (corporateDetails.isPresent()) {
//			log.info("corporateDetailsEntity From update Corporate :: " + corporateDetails.get());
            corporateDetailsEntity = corporateDetails.get();

//			corporateDetailsEntity.setPolicyType(corporateDetailsDto.getPolicyType());
//			corporateDetailsEntity.setProdCategoryId(corporateDetailsDto.getProdCategoryId());
//			corporateDetailsEntity.setProductId(corporateDetailsDto.getProductId());
//			corporateDetailsEntity.setRfqId(rfqIdValue);
//
//			corporateDetailsEntity.setAddress(corporateDetailsDto.getAddress());
//			corporateDetailsEntity.setContactName(corporateDetailsDto.getContactName());
//			corporateDetailsEntity.setEmail(corporateDetailsDto.getEmail());
//			corporateDetailsEntity.setNob(corporateDetailsDto.getNob());
//			corporateDetailsEntity.setPhNo(corporateDetailsDto.getPhNo());
//
//			corporateDetailsEntity.setInsuredName(corporateDetailsDto.getInsuredName());
//			corporateDetailsEntity.setIntermediaryContactName(corporateDetailsDto.getIntermediaryContactName());
//			corporateDetailsEntity.setIntermediaryEmail(corporateDetailsDto.getIntermediaryEmail());
//			corporateDetailsEntity.setIntermediaryName(corporateDetailsDto.getIntermediaryName());
//			corporateDetailsEntity.setIntermediaryPhNo(corporateDetailsDto.getIntermediaryPhNo());
//
//			corporateDetailsEntity.setTpaContactName(corporateDetailsDto.getTpaContactName());
//			corporateDetailsEntity.setTpaEmail(corporateDetailsDto.getTpaEmail());
//			corporateDetailsEntity.setTpaName(corporateDetailsDto.getTpaName());
//			corporateDetailsEntity.setTpaPhNo(corporateDetailsDto.getTpaPhNo());
//
//			corporateDetailsEntity.setAppStatus(corporateDetailsEntity.getAppStatus());
//			corporateDetailsEntity.setRecordStatus(corporateDetailsEntity.getRecordStatus());
//
//			corporateDetailsEntity.setUpdateDate(new SimpleDateFormat("yyyy-MM-dd").format(new Date()));
//
//			if (corporateDetailsDto.getLocation() != null) {
//				Optional<Location> location = locationRepository
//						.findById(Long.parseLong(corporateDetailsDto.getLocation()));
//				corporateDetailsEntity.setLocation(location.get());
//			} else {
//				corporateDetailsEntity.setLocation(null);
//			}

            corporateDetailsDto.setAddress(corporateDetailsEntity.getAddress());
            corporateDetailsDto.setAppStatus(corporateDetailsEntity.getAppStatus());
            corporateDetailsDto.setContactName(corporateDetailsEntity.getContactName());
            corporateDetailsDto.setCreateDate(corporateDetailsEntity.getCreateDate());
            corporateDetailsDto.setEmail(corporateDetailsEntity.getEmail());
            corporateDetailsDto.setInsuredName(corporateDetailsEntity.getInsuredName());
            corporateDetailsDto.setIntermediaryContactName(corporateDetailsEntity.getIntermediaryContactName());
            corporateDetailsDto.setIntermediaryEmail(corporateDetailsEntity.getIntermediaryEmail());
            corporateDetailsDto.setIntermediaryName(corporateDetailsEntity.getIntermediaryName());
            corporateDetailsDto.setIntermediaryPhNo(corporateDetailsEntity.getIntermediaryPhNo());
            if (corporateDetailsDto.getLocation() != null) {
                Optional<Location> location = locationRepository
                        .findById(Long.parseLong(corporateDetailsDto.getLocation()));
                corporateDetailsDto.setLocation(location.get().getLocationName());
            } else {
                corporateDetailsEntity.setLocation(null);
            }
            corporateDetailsDto.setNob(corporateDetailsEntity.getNob());
            corporateDetailsDto.setPhNo(corporateDetailsEntity.getPhNo());
            corporateDetailsDto.setPolicyType(corporateDetailsEntity.getPolicyType());
            corporateDetailsDto.setProdCategoryId(corporateDetailsEntity.getProdCategoryId());

            if (corporateDetailsDto.getProductId() != null) {
                Optional<Product> product = prodRepo.findByProductId(corporateDetailsDto.getProductId());
                corporateDetailsDto.setProduct(product.get().getProductName());
            }

            if (corporateDetailsDto.getProdCategoryId() != null) {
                ProductCategory prodCategory = prodCategoryRepo
                        .findBycategoryId(corporateDetailsDto.getProdCategoryId());
                corporateDetailsDto.setProductCategory(prodCategory.getCategoryName());
            }
            corporateDetailsDto.setProductId(corporateDetailsEntity.getProductId());
            corporateDetailsDto.setRecordStatus(corporateDetailsEntity.getRecordStatus());
            corporateDetailsDto.setRfqId(corporateDetailsEntity.getRfqId());
            corporateDetailsDto.setTpaContactName(corporateDetailsEntity.getTpaContactName());
            corporateDetailsDto.setTpaEmail(corporateDetailsEntity.getTpaEmail());
            corporateDetailsDto.setTpaName(corporateDetailsEntity.getTpaName());
            corporateDetailsDto.setTpaPhNo(corporateDetailsEntity.getTpaPhNo());
            corporateDetailsDto.setUpdateDate(new SimpleDateFormat("yyyy-MM-dd").format(new Date()));

            corporateDetailsRepo.save(corporateDetailsEntity);
        }
        return corporateDetailsDto;
    }

    @Override
    public void sendEmailWithAttachment(String toEmail, String subject, String body, String attachmentFileName) {
        MimeMessage message = mailSender.createMimeMessage();
        try {
            MimeMessageHelper helper = new MimeMessageHelper(message, true);
            helper.setTo(toEmail);
            helper.setSubject(subject);
            helper.setText(body);

            // Load the PDF file from the resources directory
            ClassPathResource pdfFile = new ClassPathResource(attachmentFileName);
            helper.addAttachment(attachmentFileName, pdfFile);

            mailSender.send(message);
        } catch (MessagingException e) {
            e.printStackTrace();
        }
    }

    @Override
    public String sendEmailWithAttachments(InsureListDto insureListDto) {
        // Email configuration

        // Sender and recipient email addresses
        String senderEmail = username;

        // Set the mail properties
        Properties properties = new Properties();
        properties.put("mail.smtp.auth", "true");
        properties.put("mail.smtp.starttls.enable", "true");
        properties.put("mail.smtp.host", host);
        properties.put("mail.smtp.port", port);

        // Create a Session object with the authentication credentials
        Session session = Session.getInstance(properties, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(username, password);
            }
        });

        try {
            // Create a MimeMessage object
            MimeMessage message = new MimeMessage(session);

            // Set the sender and recipient addresses
            message.setFrom(new InternetAddress(senderEmail));
            // Set the email subject and body
            message.setSubject("Insure List");
            message.setText("This test mail");

            // Send the email
            MimeBodyPart messageBodyPart2 = new MimeBodyPart();
            String filename = emailUrl;
            DataSource source = new FileDataSource(filename);
            messageBodyPart2.setDataHandler(new DataHandler(source));
            messageBodyPart2.setFileName(filename);
            Multipart multipart = new MimeMultipart();
            multipart.addBodyPart(messageBodyPart2);
            message.setContent(multipart);
            Transport.send(message);
        } catch (MessagingException e) {
            e.getMessage();
        }
        return senderEmail;
    }

    @Override
    public byte[] getEmployeeData(String id) {
//		List<EmployeeDepedentDetailsEntity> findAll = empDepRepo.getByrfqId(id);
//		EmployeeDataReportPdfGenerator pdf = new EmployeeDataReportPdfGenerator();
//		byte[] generateEmployeeDataReport = pdf.generateEmployeeDeptData(findAll);
//		return generateEmployeeDataReport;

        Optional<CoverageDetailsEntity> findByRfqId = coverageDetailsRepo.findByRfqId(id);
        String empDepFilePath = findByRfqId.get().getEmpDepDataFilePath();
        ByteArrayOutputStream arrayOutputStream = new ByteArrayOutputStream();

        FileInputStream fileInputStream;
        try {
            fileInputStream = new FileInputStream(new File(empDepFilePath));

            byte[] buffer = new byte[1024];
            int read;
            while ((read = fileInputStream.read(buffer)) != -1) {
                arrayOutputStream.write(buffer, 0, read);
            }
        } catch (IOException e) {
            // TODO Auto-generated catch block
            e.printStackTrace();
        }

        return arrayOutputStream.toByteArray();

    }

    @Override
    public byte[] getIrdaData(String rfqId) throws IOException {
        CorporateDetailsEntity corporateDetails = corporateDetailsRepo.findByRfqId(rfqId).get();
        Optional<ExpiryPolicyDetails> findByrfqId = expiryPolicyDetailsRepository.findByrfqId(rfqId);
        CoverageDetailsEntity coverageDetailsEntity = coverageDetailsRepo.findByRfqId(rfqId).get();
        List<String> employeeRelations = employeeRepository.findAllRelationShipByRfqId(rfqId);
        log.error("relation :{} ", employeeRelations);
        log.error("Count :{}", employeeRelations.size());
        ExpiryPolicyDetails expiryPolicyDetails = null;
        if (!findByrfqId.isEmpty()) {
            expiryPolicyDetails = findByrfqId.get();
        }

        return irda.generateEmployeeDataReport(corporateDetails, expiryPolicyDetails, coverageDetailsEntity,
                employeeRelations);
    }

    @Override
    public DashBoardDto getCooperateDetailsInfoBasedOn_Month_Year(String month, int year) {
        int totalData = 0;
        Month monthData = Month.valueOf(month.toUpperCase());
        int monthValue = monthData.getValue();

        List<CooperateDetailsGraphDto> getAllDashBoardDetails = new LinkedList<>();
        Set<String> allAppStatus = corporateDetailsRepo.findAll().stream().filter(data -> data.getCreateDate() != null)
                .filter(data -> data.getAppStatus() != null).map(CorporateDetailsEntity::getAppStatus)
                .collect(Collectors.toSet());

        log.info("{} ", allAppStatus);

        for (String appStatusData : allAppStatus) {
            long count = corporateDetailsRepo.findAll().stream().filter(data -> data.getCreateDate() != null)
                    .filter(data -> data.getAppStatus() != null).filter(data -> {
                        String[] createDateParts = data.getCreateDate().split(" ")[0].split("-");
                        int dbYear = Integer.parseInt(createDateParts[2]);
                        int dbMonth = Integer.parseInt(createDateParts[1]);
                        return dbYear == year && dbMonth == monthValue && data.getAppStatus().equals(appStatusData);
                    }).count();

            totalData += count;
            getAllDashBoardDetails.add(CooperateDetailsGraphDto.builder().count(count).status(appStatusData).build());
        }

        return DashBoardDto.builder().getCooperateDetailsGraphDtos(getAllDashBoardDetails).totalCount(totalData)
                .build();
    }

    @Override
    public List<GetRfqCountWithLocationDto> getApplicationStatusCountByLocation(Long locationId) {
        // Check if the locationId is valid before proceeding
        Optional<Location> locationOptional = locationRepository.findById(locationId);
        if (locationOptional.isEmpty()) {
            // Handle the case where the location is not found
            return Collections.emptyList();
        }

        Location location = locationOptional.get();

        if (location == null) {
            return Collections.emptyList();
        }

        // Filter out null values before mapping to appStatus
        Set<String> collectStatus = corporateDetailsRepo.findAll().stream()
                .filter(data -> Objects.nonNull(data.getLocation()) && data.getLocation().equals(location))
                .map(data -> data.getAppStatus()).collect(Collectors.toSet());

        List<GetRfqCountWithLocationDto> getAllLocationData = new LinkedList<>();
        for (String value : collectStatus) {
            GetRfqCountWithLocationDto getRfqCount = new GetRfqCountWithLocationDto();
            long count = corporateDetailsRepo.findAll().stream()
                    .filter(data1 -> Objects.nonNull(data1.getAppStatus())
                            && data1.getAppStatus().equalsIgnoreCase(value) && Objects.nonNull(data1.getLocation())
                            && data1.getLocation().getLocationId() == locationId)
                    .count();
            getRfqCount.setAppStatus(value);
            getRfqCount.setCount(count);
            getAllLocationData.add(getRfqCount);
        }
        return getAllLocationData;
    }

}
