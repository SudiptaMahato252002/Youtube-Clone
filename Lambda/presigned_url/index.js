const {S3Client, PutObjectCommand}=require("@aws-sdk/client-s3")
const {getSignedUrl}=require("@aws-sdk/s3-request-presigner")
const {randomUUID}=require('crypto')


const s3Client=new S3Client({region:process.env.AWS_REGION||"ap-south-1"})
const RAW_BUCKET=process.env.RAW_BUCKET_NAME
const PRESIGNED_URL_TTL_SECONDS=parseInt(process.env.PRESIGNED_URL_TTL_SECONDS||"300")


exports.handler =async(event)=>{
    console.log(JSON.stringify(event))

    try 
    {
        const body=JSON.parse(event.body||"{}")
        const {userId,fileName,contentType}=body
        if(!userId||typeof userId!=="string")
        {
            return response(400,{ error: "userId is required and must be a string" });
        }

        if(!fileName|| typeof fileName!=="string")
        {
            return response(400,{ error: "fileName is required and must be a string" });
        }
        if(!contentType||!contentType.startsWith("video/"))
        {
            return response(400, { error: "contentType must be a video/* MIME type" });
        }

        const videoId=randomUUID()
        const safeFileName = fileName.replace(/[^a-zA-Z0-9._-]/g, "_")
        const s3Key=`raw/${userId}/${videoId}/${safeFileName}`
        const command=new PutObjectCommand({
            Bucket: RAW_BUCKET,
            Key: s3Key,
            ContentType: contentType,
        })

        const presignedUrl=await getSignedUrl(s3Client,command,{
            expiresIn: PRESIGNED_URL_TTL_SECONDS
        })

        console.log(`Generated presigned URL for videoId=${videoId}, key=${s3Key}`);

        return response(200,{
            userId,
            videoId,
            uploadUrl: presignedUrl,
            s3Key,
            expiresIn: PRESIGNED_URL_TTL_SECONDS,
            instructions:{
                method: "PUT",
                headers: { "Content-Type": contentType },
                note: "Upload the raw video file using a PUT request to uploadUrl with the Content-Type header set.",
            }
        })

        
    } 
    catch (err) 
    {
        console.error("Error generating presigned URL:", err);
        return response(500, { error: "Internal server error", details: err.message });    
    }

    
}

function response(statusCode,body)
{
    return {
        statusCode,
        headers:{
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*",
            "Access-Control-Allow-Methods": "POST, OPTIONS",
            "Access-Control-Allow-Headers": "Content-Type",
        },
        body: JSON.stringify(body)
    }
}