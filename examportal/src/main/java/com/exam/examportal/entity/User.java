 package com.exam.examportal.entity;
 
 import com.exam.examportal.entity.Authority;
 import com.exam.examportal.entity.User;
 import com.exam.examportal.entity.UserRole;
 import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonProperty;
 import java.util.Collection;
 import java.util.HashSet;
 import java.util.Set;
 import javax.persistence.CascadeType;
 import javax.persistence.Entity;
 import javax.persistence.FetchType;
 import javax.persistence.GeneratedValue;
 import javax.persistence.GenerationType;
 import javax.persistence.Id;
 import javax.persistence.OneToMany;
 import javax.persistence.Table;
 import org.springframework.security.core.GrantedAuthority;
 import org.springframework.security.core.userdetails.UserDetails;

 @Entity
 @Table(name = "users")
 public class User implements UserDetails {
   @Id
   @GeneratedValue(strategy = GenerationType.IDENTITY)
   private long id;
   
   private String username;
   
   @JsonProperty(access = JsonProperty.Access.WRITE_ONLY)
   private String password;
   
   private String firstname;
   
   private String lastname;
   
   private String email;

   private boolean emailVerified = false;
   
   private String phone;
   
   private String profile;
   
   private boolean enabled = true;
   
   @OneToMany(cascade = {CascadeType.ALL}, fetch = FetchType.EAGER, mappedBy = "user")
   @JsonIgnore
   private Set<UserRole> userRoles = new HashSet<>();
   
   public User(long id, String username, String password, String firstname, String lastname, String email, String phone, String profile, boolean enabled, Set<UserRole> userRoles) {
     this.id = id;
     this.username = username;
     this.password = password;
     this.firstname = firstname;
     this.lastname = lastname;
     this.email = email;
     this.phone = phone;
     this.profile = profile;
     this.enabled = enabled;
     this.userRoles = userRoles;
   }
   
   public long getId() {
     return this.id;
   }
   
   public void setId(long id) {
     this.id = id;
   }
   
   public String getUsername() {
     return this.username;
   }
   
   public void setUsername(String username) {
     this.username = username;
   }
   
   public String getPassword() {
     return this.password;
   }
   
   public void setPassword(String password) {
     this.password = password;
   }
   
   public String getFirstname() {
     return this.firstname;
   }
   
   public void setFirstname(String firstname) {
     this.firstname = firstname;
   }
   
   public String getLastname() {
     return this.lastname;
   }
   
   public void setLastname(String lastname) {
     this.lastname = lastname;
   }
   
   public String getEmail() {
     return this.email;
   }

   public boolean isEmailVerified() { return emailVerified; }

   public void setEmailVerified(boolean emailVerified) { this.emailVerified = emailVerified; }
   
   public void setEmail(String email) {
     this.email = email;
   }
   
   public String getPhone() {
     return this.phone;
   }
   
   public void setPhone(String phone) {
     this.phone = phone;
   }
   
   public String getProfile() {
     return this.profile;
   }
   
   public void setProfile(String profile) {
     this.profile = profile;
   }
   
   public boolean isEnabled() {
     return this.enabled;
   }
   
   public void setEnabled(boolean enabled) {
     this.enabled = enabled;
   }
   
   public Set<UserRole> getUserRoles() {
     return this.userRoles;
   }
   
   public void setUserRoles(Set<UserRole> userRoles) {
     this.userRoles = userRoles;
   }
   
   public String toString() {
     return "User [id=" + this.id + ", username=" + this.username + ", password=[PROTECTED], firstname=" + this.firstname + 
       ", lastname=" + this.lastname + ", email=" + this.email + ", phone=" + this.phone + ", profile=" + this.profile + 
       ", enabled=" + this.enabled + ", userRoles=" + this.userRoles + "]";
   }
   
//   public Collection<? extends GrantedAuthority> getAuthorities() {
//     Set<Authority> set = new HashSet<>();
//     this.userRoles.forEach(userRole -> paramSet.add(new Authority(userRole.getRole().getRolename())));
//     return (Collection)set;
//   }
   
   @Override
	public Collection<? extends GrantedAuthority> getAuthorities() {

		Set<Authority> set=new HashSet<>();

		this.userRoles.forEach(userRole ->{
			set.add(new Authority(userRole.getRole().getRolename()));
		} );

		return set;
	}

   
   public boolean isAccountNonExpired() {
     return true;
   }
   
   public boolean isAccountNonLocked() {
     return true;
   }
   
   public boolean isCredentialsNonExpired() {
     return true;
   }
   
   public User() {}
 }
