package com.VideoProcessing.Service;


import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;

import com.VideoProcessing.Request.UploadRequest;
import com.VideoProcessing.Response.UploadResposne;

import lombok.RequiredArgsConstructor;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

@Service
@RequiredArgsConstructor
public class UploadService 
{
    private final ObjectMapper objectMapper;
    private final RestTemplate restTemplate=new RestTemplate();

    @Value("${aws.api.presigned-url-endpoint}")
    private String presignedUrlEndpoint;

    public UploadResposne requestUploadUrl(UploadRequest request)
    {
        // log.info("Requesting presigned URL via API Gateway for file={}", request.getFileName());
        try 
        {
            String requestBody=objectMapper.writeValueAsString(request);
            HttpHeaders headers=new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            HttpEntity<String> httpRequest=new HttpEntity<>(requestBody,headers);
            ResponseEntity<String> response=restTemplate.exchange(presignedUrlEndpoint,HttpMethod.POST,httpRequest,String.class);
            
            if (!response.getStatusCode().is2xxSuccessful()) 
            {
                // log.error("API Gateway returned non-200: {}", response.getBody());
                throw new RuntimeException("Failed to get presigned URL");
            }
            return parseResposne(response.getBody());
            
        } 
        catch (Exception e) 
        {
            throw new RuntimeException("Unable to generate upload URL", e);
        }
    }

    private UploadResposne parseResposne(String responseBody)
        {
            try 
            {
                JsonNode root=objectMapper.readTree(responseBody);
                return UploadResposne.builder()
                    .uploadUlr(root.get("uploadUrl").asText())
                    .expiresIn(root.get("expiresIn").asInt())
                    .s3Key(root.get("s3Key").asText())
                .build();
                
            } 
            catch (Exception e) 
            {
                throw new RuntimeException("Failed to parse API response: " + responseBody, e);
            }
        }

    
}
