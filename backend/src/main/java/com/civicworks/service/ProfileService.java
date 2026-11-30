package com.civicworks.service;

import com.civicworks.model.mysql.Employment;
import com.civicworks.model.mysql.Skill;
import com.civicworks.model.mysql.User;
import com.civicworks.model.redis.SocialPost;
import com.civicworks.repository.mysql.EmploymentRepository;
import com.civicworks.repository.mysql.SkillRepository;
import com.civicworks.repository.mysql.UserRepository;
import com.civicworks.repository.redis.SocialPostRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class ProfileService {

    private final UserRepository userRepository;
    private final SkillRepository skillRepository;
    private final EmploymentRepository employmentRepository;
    private final SocialPostRepository postRepository;

    public ProfileService(UserRepository userRepository, SkillRepository skillRepository,
            EmploymentRepository employmentRepository, SocialPostRepository postRepository) {
        this.userRepository = userRepository;
        this.skillRepository = skillRepository;
        this.employmentRepository = employmentRepository;
        this.postRepository = postRepository;
    }

    public User getProfile(Long userId) {
        return userRepository.findById(userId).orElseThrow(() -> new RuntimeException("User not found"));
    }

    public List<SocialPost> getWall(Long userId) {
        return postRepository.findByAuthorId(userId);
    }

    @Transactional
    public Employment requestEmployment(Long employeeId, Long employerId, String role) {
        User employee = getProfile(employeeId);
        User employer = getProfile(employerId);
        if (employer.getRole() != User.UserRole.COMPANY) {
            throw new RuntimeException("Target user is not a company");
        }

        Employment emp = Employment.builder()
                .employee(employee)
                .employer(employer)
                .role(role)
                .startDate(java.time.LocalDate.now())
                .isValidated(false)
                .build();
        return employmentRepository.save(emp);
    }

    @Transactional
    public Employment validateEmployment(Long employmentId, Long employerId) {
        Employment emp = employmentRepository.findById(employmentId)
                .orElseThrow(() -> new RuntimeException("Employment not found"));
        if (!emp.getEmployer().getId().equals(employerId)) {
            throw new RuntimeException("Unauthorized employer");
        }
        emp.setValidated(true);
        return employmentRepository.save(emp);
    }

    @Transactional
    public List<Skill> addSkill(Long userId, String skillName, String category) {
        User user = getProfile(userId);
        Skill skill = skillRepository.findByName(skillName);
        if (skill == null) {
            skill = Skill.builder().name(skillName).category(category).build();
            skill = skillRepository.save(skill);
        }

        if (!user.getSkills().contains(skill)) {
            user.getSkills().add(skill);
            userRepository.save(user);
        }
        return user.getSkills();
    }

    @Transactional
    public User updateProfile(Long userId, User updatedData) {
        User user = getProfile(userId);
        if (updatedData.getFullName() != null)
            user.setFullName(updatedData.getFullName());
        if (updatedData.getCountry() != null)
            user.setCountry(updatedData.getCountry());
        if (updatedData.getProvince() != null)
            user.setProvince(updatedData.getProvince());
        if (updatedData.getLocality() != null)
            user.setLocality(updatedData.getLocality());
        if (updatedData.getAddress() != null)
            user.setAddress(updatedData.getAddress());
        if (updatedData.getFloor() != null)
            user.setFloor(updatedData.getFloor());
        if (updatedData.getPostalCode() != null)
            user.setPostalCode(updatedData.getPostalCode());
        if (updatedData.getPhoneNumber() != null)
            user.setPhoneNumber(updatedData.getPhoneNumber());
        if (updatedData.getProfileImageUrl() != null)
            user.setProfileImageUrl(updatedData.getProfileImageUrl());
        if (updatedData.getBio() != null)
            user.setBio(updatedData.getBio());
        if (updatedData.getWebsiteOrSocialLink() != null)
            user.setWebsiteOrSocialLink(updatedData.getWebsiteOrSocialLink());

        // Identity Verification (Argentina DNI & CUIT)
        if (updatedData.getDni() != null)
            user.setDni(updatedData.getDni());
        if (updatedData.getCuit() != null)
            user.setCuit(updatedData.getCuit());

        // Security Settings
        if (updatedData.getSecurityQuestion() != null)
            user.setSecurityQuestion(updatedData.getSecurityQuestion());
        if (updatedData.getSecurityAnswer() != null)
            user.setSecurityAnswer(updatedData.getSecurityAnswer());

        // Role specifics
        if (updatedData.getBirthDate() != null)
            user.setBirthDate(updatedData.getBirthDate());
        if (updatedData.getProfession() != null)
            user.setProfession(updatedData.getProfession());
        if (updatedData.getFoundationDate() != null)
            user.setFoundationDate(updatedData.getFoundationDate());
        if (updatedData.getIndustry() != null)
            user.setIndustry(updatedData.getIndustry());
        if (updatedData.getTaxCategory() != null)
            user.setTaxCategory(updatedData.getTaxCategory());
        if (updatedData.getEmployeeCount() != null)
            user.setEmployeeCount(updatedData.getEmployeeCount());

        return userRepository.save(user);
    }
}
