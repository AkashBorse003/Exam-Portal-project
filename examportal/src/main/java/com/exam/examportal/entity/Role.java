package com.exam.examportal.entity;

import com.exam.examportal.entity.Role;
import com.exam.examportal.entity.UserRole;
import java.util.HashSet;
import java.util.Set;
import javax.persistence.CascadeType;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.Id;
import javax.persistence.OneToMany;
import javax.persistence.Table;

@Entity
@Table(name = "role")
public class Role {
  @Id
  private long roleid;
  
  private String rolename;
  
  @OneToMany(cascade = {CascadeType.ALL}, fetch = FetchType.LAZY, mappedBy = "role")
  private Set<UserRole> userRole = new HashSet<>();
  
  public Role() {}
  
  public Role(long roleid, String rolename, Set<UserRole> userRole) {
    this.roleid = roleid;
    this.rolename = rolename;
    this.userRole = userRole;
  }
  
  public long getRoleid() {
    return this.roleid;
  }
  
  public void setRoleid(long roleid) {
    this.roleid = roleid;
  }
  
  public String getRolename() {
    return this.rolename;
  }
  
  public void setRolename(String rolename) {
    this.rolename = rolename;
  }
  
  public Set<UserRole> getUserRole() {
    return this.userRole;
  }
  
  public void setUserRole(Set<UserRole> userRole) {
    this.userRole = userRole;
  }
  
  public String toString() {
    return "Role [roleid=" + this.roleid + ", rolename=" + this.rolename + ", userRole=" + this.userRole + "]";
  }
}

//
//import java.util.HashSet;
//import java.util.Set;
//
//import javax.persistence.CascadeType;
//import javax.persistence.Entity;
//import javax.persistence.FetchType;
//import javax.persistence.Id;
//import javax.persistence.OneToMany;
//import javax.persistence.Table;
//
//@Entity
//@Table(name = "role")
//public class Role {
//
//	@Id
//	private long roleid;
//	private String rolename;
//
//	@OneToMany(cascade = CascadeType.ALL,fetch = FetchType.LAZY,mappedBy = "role")
//	private Set<UserRole> userRole=new HashSet<>();
//
//	public Role() {
//		super();
//		// TODO Auto-generated constructor stub
//	}
//
//	public Role(long roleid, String rolename, Set<UserRole> userRole) {
//		super();
//		this.roleid = roleid;
//		this.rolename = rolename;
//		this.userRole = userRole;
//	}
//
//	public long getRoleid() {
//		return roleid;
//	}
//
//	public void setRoleid(long roleid) {
//		this.roleid = roleid;
//	}
//
//	public String getRolename() {
//		return rolename;
//	}
//
//	public void setRolename(String rolename) {
//		this.rolename = rolename;
//	}
//
//	public Set<UserRole> getUserRole() {
//		return userRole;
//	}
//
//	public void setUserRole(Set<UserRole> userRole) {
//		this.userRole = userRole;
//	}
//
//	@Override
//	public String toString() {
//		return "Role [roleid=" + roleid + ", rolename=" + rolename + ", userRole=" + userRole + "]";
//	}
//
//
//}
