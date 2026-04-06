package com.VideoProcessing.Response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UploadResposne 
{
    private String uploadUlr;
    private String s3Key;
    private int expiresIn;
    
}
