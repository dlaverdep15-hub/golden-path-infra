variable "project_id" {
  type = string
}
variable "region" {
  type    = string
  default = "us-central1"
}
variable "env" {
  type    = string
  default = "demo"
}
variable "labels" {
  type = map(string)
  default = {
    proyecto         = "golden-path-ia"
    ambiente         = "demo"
    centro_costo     = "plataforma"
    administrado_por = "terraform"
  }
}
