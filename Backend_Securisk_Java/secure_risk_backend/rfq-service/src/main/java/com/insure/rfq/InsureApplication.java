package com.insure.rfq;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

import io.swagger.v3.oas.annotations.OpenAPIDefinition;
import io.swagger.v3.oas.annotations.info.Info;

@SpringBootApplication
@OpenAPIDefinition(info = @Info(title = "RFQ", version = "1.0"))

public class InsureApplication{

	public static void main(String[] args) {
		SpringApplication.run(InsureApplication.class, args);
	}
}
