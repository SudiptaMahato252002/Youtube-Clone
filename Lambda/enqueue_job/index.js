import {SQSClient,SendMessageCommand} from "@aws-sdk/client-sqs"


const sqs=new SQSClient({region:process.env.AWS_REGION||"ap-south-1"})
const SQS_URL=process.env.SQS_URL
const TARGET_RESOLUTIONS=["720p","480p"]

const results=[]

export const handler=async(event)=>{
    console.log("EventBridge event:", JSON.stringify(event, null, 2));
    const detail= event.detail
    console.log(JSON.stringify(detail))
    const bucket=detail.bucket.name
    const key=decodeURIComponent(detail.object.key.replace(/\+/g," "))
    console.log(`Received file: ${key}`);

    if(!key.startsWith('raw/'))
    {
         console.log("Skipping file (not under raw/)");
        return { statusCode: 200 };
    }

    const parts=key.split("/")

    if(parts.length<4)
    {
        console.log("Invalid key format, skipping:", key);
        return { statusCode: 200 };
    }

    const userId = parts[1];
    const videoId = parts[2];
    const fileName = parts.slice(3).join("/");

    const message={
        userId:userId,
        videoId:videoId,
        fileName:fileName,
        sourceBucket: bucket,
        sourceKey: key,
        // objectSizeBytes: objectSize,
        // uploadedAt: eventTime,
        targetResolutions: TARGET_RESOLUTIONS,
        enqueuedAt: new Date().toISOString()
    }

    console.log("Sending message to SQS:", message);
    const result=await sqs.send(new SendMessageCommand({
        QueueUrl:SQS_URL,
        MessageBody: JSON.stringify(message),
        MessageAttributes: {
        videoId: {
          DataType: "String",
          StringValue: videoId,
        }
      }
    }))

    console.log("Message sent:", result.MessageId);
    results.push({
      videoId:videoId,
      sourceKey: key,
      sqsMessageId: result.MessageId,
    });
  
 
    console.log(`Enqueue complete. Processed ${results.length} record(s).`);
    return { statusCode: 200, processedRecords: results };
}