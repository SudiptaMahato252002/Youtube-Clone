package com.VideoProcessing.Controller;

import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.VideoProcessing.Request.UploadRequest;
import com.VideoProcessing.Response.UploadResposne;
import com.VideoProcessing.Service.UploadService;

import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/api/upload")
@RequiredArgsConstructor
public class UploadController 
{
    private final UploadService uploadService;

    @PostMapping
    public UploadResposne uploadController(@RequestBody UploadRequest request)
    {
        return uploadService.requestUploadUrl(request);
    }
    
}
