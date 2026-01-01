enum LeaveStatus {
  pendingLeader,
  rejectedLeader,
  approvedLeader,
  pendingAdmin,
  rejectedAdmin,
  approvedAdmin,
}

extension LeaveStatusExtension on LeaveStatus {
  String get value {
    switch (this) {
      case LeaveStatus.pendingLeader:
        return "pending_leader";
      case LeaveStatus.rejectedLeader:
        return "rejected_leader";
      case LeaveStatus.approvedLeader:
        return "approved_leader";
      case LeaveStatus.pendingAdmin:
        return "pending_admin";
      case LeaveStatus.rejectedAdmin:
        return "rejected_admin";
      case LeaveStatus.approvedAdmin:
        return "approved_admin";
    }
  }

  static LeaveStatus fromString(String status) {
    switch (status) {
      case "pending_leader":
        return LeaveStatus.pendingLeader;
      case "rejected_leader":
        return LeaveStatus.rejectedLeader;
      case "approved_leader":
        return LeaveStatus.approvedLeader;
      case "pending_admin":
        return LeaveStatus.pendingAdmin;
      case "rejected_admin":
        return LeaveStatus.rejectedAdmin;
      case "approved_admin":
        return LeaveStatus.approvedAdmin;
      default:
        throw ArgumentError("Unknown status: $status");
    }
  }
}
