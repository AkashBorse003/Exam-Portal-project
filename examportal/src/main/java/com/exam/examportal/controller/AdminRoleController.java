package com.exam.examportal.controller;

import com.exam.examportal.entity.Role;
import com.exam.examportal.entity.User;
import com.exam.examportal.entity.UserRole;
import com.exam.examportal.repo.RoleRepository;
import com.exam.examportal.repo.UserRepository;
import com.exam.examportal.repo.UserRoleRepository;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import javax.transaction.Transactional;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/admin/access")
@PreAuthorize("hasAuthority('ADMIN')")
public class AdminRoleController {
    private final UserRepository users;
    private final RoleRepository roles;
    private final UserRoleRepository userRoles;

    public AdminRoleController(UserRepository users, RoleRepository roles, UserRoleRepository userRoles) {
        this.users = users; this.roles = roles; this.userRoles = userRoles;
    }

    @GetMapping("/roles")
    public List<RoleSummary> listRoles() {
        List<RoleSummary> result = new ArrayList<RoleSummary>();
        for (Role role : roles.findAll()) result.add(new RoleSummary(role.getRoleid(), role.getRolename()));
        return result;
    }

    @PutMapping("/users/{userId}/roles")
    @Transactional
    public ResponseEntity<?> replaceRoles(@PathVariable Long userId, @RequestBody RoleAssignmentRequest request) {
        if (request == null || request.getRoleIds() == null || request.getRoleIds().isEmpty())
            return ResponseEntity.badRequest().body("At least one role is required");
        User user = users.findById(userId).orElse(null);
        if (user == null) return ResponseEntity.notFound().build();
        Set<Role> selected = new HashSet<Role>();
        for (Long roleId : request.getRoleIds()) {
            Role role = roles.findById(roleId).orElse(null);
            if (role == null) return ResponseEntity.badRequest().body("Unknown role id: " + roleId);
            selected.add(role);
        }
        boolean currentlyAdmin = user.getAuthorities().stream().anyMatch(a -> "ADMIN".equals(a.getAuthority()));
        boolean willBeAdmin = selected.stream().anyMatch(r -> "ADMIN".equals(r.getRolename()));
        if (currentlyAdmin && !willBeAdmin && users.countByUserRolesRoleRolename("ADMIN") <= 1)
            return ResponseEntity.status(409).body("The last administrator cannot be demoted");

        userRoles.deleteByUserId(userId);
        user.getUserRoles().clear();
        for (Role role : selected) {
            UserRole link = new UserRole(); link.setUser(user); link.setRole(role);
            userRoles.save(link); user.getUserRoles().add(link);
        }
        return ResponseEntity.ok(new RoleAssignmentResponse(userId, request.getRoleIds()));
    }

    public static class RoleAssignmentRequest {
        private List<Long> roleIds;
        public List<Long> getRoleIds() { return roleIds; }
        public void setRoleIds(List<Long> roleIds) { this.roleIds = roleIds; }
    }
    public static class RoleSummary {
        private final Long id; private final String name;
        public RoleSummary(Long id, String name) { this.id = id; this.name = name; }
        public Long getId() { return id; }
        public String getName() { return name; }
    }
    public static class RoleAssignmentResponse {
        private final Long userId; private final List<Long> roleIds;
        public RoleAssignmentResponse(Long userId, List<Long> roleIds) { this.userId = userId; this.roleIds = roleIds; }
        public Long getUserId() { return userId; }
        public List<Long> getRoleIds() { return roleIds; }
    }
}
