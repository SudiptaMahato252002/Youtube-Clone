package com.VideoTranscodingWorker.Worker;

import java.io.IOException;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;

import org.springframework.stereotype.Component;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.model.GetObjectRequest;
import software.amazon.awssdk.services.s3.model.PutObjectRequest;
import software.amazon.awssdk.services.sqs.SqsClient;
import software.amazon.awssdk.services.sqs.model.DeleteMessageRequest;
import software.amazon.awssdk.services.sqs.model.Message;
import software.amazon.awssdk.services.sqs.model.ReceiveMessageRequest;

@Component
public class TranscodingWorker 
{
    // @Value("${aws.api.SQS_URL}")
    private static final String QUEUE_URL="https://sqs.ap-south-1.amazonaws.com/371061166690/video-platform-video-processing-dev";

    // @Value("${aws.api.BUCKET_NAME}")
    private static final String BUCKET_NAME="video-platform-raw-videos-dev";

    private final SqsClient sqs=SqsClient.create();
    private final S3Client s3=S3Client.create();
    private final ObjectMapper objectMapper=new ObjectMapper();


    public void start()
    {
        if (QUEUE_URL == null || BUCKET_NAME == null) {
            throw new IllegalStateException(
                "QUEUE_URL and BUCKET_NAME environment variables must be set"
            );
        }
        while(true)
        {
            ReceiveMessageRequest request=ReceiveMessageRequest.builder()
                            .queueUrl(QUEUE_URL)
                            .maxNumberOfMessages(1)
                            .waitTimeSeconds(20)
                            .build();
            List<Message> messages=sqs.receiveMessage(request).messages();           
            for(Message message:messages)
            {

                System.out.println("RAW MESSAGE: " + message.body());
                try 
                {
                    processMessage(message);
                    deleteMessage(message);
                    
                } catch (Exception e) {
                     System.err.println("❌ Error processing message:");
                        e.printStackTrace();
                }
                
            }
        }
    }

    private void processMessage(Message message)throws Exception
    {
        JsonNode event=objectMapper.readTree(message.body());
        // String key=event.get("detail").get("object").get("key").asText();
        String userId=event.get("userId").asText();
        String videoId=event.get("videoId").asText();
        String key = event.get("sourceKey").asText();
        String bucket = event.get("sourceBucket").asText();

        System.out.println("UserId:"+userId);
        System.out.println("Bucket-name:"+bucket);
        System.out.println("Processing: " + key);

        String inputFile="tmp/input.mp4";
        String outputFile="tmp/output.mp4";
        downloadFromS3(key, inputFile);
        transcode(inputFile, outputFile);
        uploadToS3("processed/" +userId +"/"+videoId+"/"+Paths.get(key).getFileName().toString(), outputFile);

    }

    private void downloadFromS3(String key,String input)
    {   
        try {
            Path path = Path.of(input);

        // ✅ Create directory if not exists
            if (path.getParent() != null) {
                java.nio.file.Files.createDirectories(path.getParent());
            }
            GetObjectRequest getObjectRequest=GetObjectRequest.builder()
                    .bucket(BUCKET_NAME)
                    .key(key)       
                    .build();
            s3.getObject(getObjectRequest,path);
        } 
        catch (Exception e) 
        {
            System.err.println("Unable to download form S3");
                        e.printStackTrace();

        }
    }

    private void transcode(String input,String output) throws IOException,InterruptedException
    {
        ProcessBuilder pb=new ProcessBuilder("ffmpeg","-i",input,"-vf","scale=1280:720",output);

        pb.inheritIO();
        Process process=pb.start();
        int exitCode=process.waitFor();
        if (exitCode != 0) {
            throw new RuntimeException("FFmpeg failed");
        }

    }

    private void uploadToS3(String key,String filePath)
    {
        PutObjectRequest putObjectRequest=PutObjectRequest.builder()
            .bucket(BUCKET_NAME)
            .key(key)
            .build();

        s3.putObject(putObjectRequest, Path.of(filePath));
    }
    private void deleteMessage(Message message) 
    {
        sqs.deleteMessage(DeleteMessageRequest.builder()
                .queueUrl(QUEUE_URL)
                .receiptHandle(message.receiptHandle())
                .build());
    }
    
}
