package com.civicworks.service;

import com.civicworks.model.mysql.PublicWorkProject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Service;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

@Service
public class ProjectEventProducer {
    private static final Logger logger = LoggerFactory.getLogger(ProjectEventProducer.class);
    private static final String TOPIC = "project-events";

    @Autowired
    private KafkaTemplate<String, PublicWorkProject> kafkaTemplate;

    public void sendProjectEvent(PublicWorkProject project) {
        logger.info("Sending project event for project ID: {}", project.getId());
        kafkaTemplate.send(TOPIC, String.valueOf(project.getId()), project);
    }
}
