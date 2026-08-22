output "Bastion_EC2_Instance_Public_IP" {
  value = aws_instance.Bastion_Host.public_ip
}
output "Private_EC2_Instance_Private_IP" {
  value = aws_instance.Private_Instance.private_ip
}