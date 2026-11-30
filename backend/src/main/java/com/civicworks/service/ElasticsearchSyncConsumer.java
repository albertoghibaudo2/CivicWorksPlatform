package com.civicworks.service;

import com.civicworks.model.elasticsearch.ProjectSearchModel;
import com.civicworks.model.mysql.PublicWorkProject;
import com.civicworks.repository.elasticsearch.ProjectSearchRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.elasticsearch.core.geo.GeoPoint;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Service;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

@Service
public class ElasticsearchSyncConsumer {
    private static final Logger logger = LoggerFactory.getLogger(ElasticsearchSyncConsumer.class);

    @Autowired
    private ProjectSearchRepository searchRepo;

    @KafkaListener(topics = "project-events", groupId = "civicworks-group")
    public void consume(PublicWorkProject project) {
        logger.info("Consumed project event for ID: {}", project.getId());

        ProjectSearchModel searchModel = new ProjectSearchModel();
        searchModel.setId(String.valueOf(project.getId()));
        searchModel.setTitle(project.getTitle());
        searchModel.setDescription(project.getDescription());
        searchModel.setZone(project.getZone());
        searchModel.setStatus(project.getStatus().name());
        searchModel.setBudgetRequired(project.getBudgetRequired());
        searchModel.setCreatedAt(project.getCreatedAt());

        if (project.getLatitude() != null && project.getLongitude() != null) {
            searchModel.setLocation(new GeoPoint(project.getLatitude(), project.getLongitude()));
        }

        searchRepo.save(searchModel);
        logger.info("Indexed project in Elasticsearch: {}", searchModel.getId());
    }
}
