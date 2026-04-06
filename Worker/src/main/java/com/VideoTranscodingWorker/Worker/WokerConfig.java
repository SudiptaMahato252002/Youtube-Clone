package com.VideoTranscodingWorker.Worker;

import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class WokerConfig 
{
    @Bean
    CommandLineRunner runWorker(TranscodingWorker worker)
    {
        return args->{
            worker.start();
        };
    }
    
}
