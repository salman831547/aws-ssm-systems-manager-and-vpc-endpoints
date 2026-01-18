# These are the "Takeaways" after the building is done.

output "connect_command_terminal" {
  description = "Copy-paste this command to open a black terminal window on your private server."
  value       = "aws ssm start-session --target ${module.compute.instance_id}"
}

output "connect_command_port_forwarding" {
  description = "Copy-paste this command to create a secret tunnel from your laptop to the database."
  value       = "aws ssm start-session --target ${module.compute.instance_id} --document-name AWS-StartPortForwardingSessionToRemoteHost --parameters '{\"host\":[\"${module.database.host}\"],\"portNumber\":[\"3306\"], \"localPortNumber\":[\"3306\"]}'"
}
