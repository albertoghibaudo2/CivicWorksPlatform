package com.civicworks.repository.elasticsearch;

import com.civicworks.model.elasticsearch.ProjectSearchModel;
import org.springframework.data.elasticsearch.repository.ElasticsearchRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface ProjectSearchRepository extends ElasticsearchRepository<ProjectSearchModel, String> {
}
