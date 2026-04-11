package com.VideoProcessing.Request;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UploadRequest 
{
    private String userId;
    private String fileName;
    private String contentType;
    
}
