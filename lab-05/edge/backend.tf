# Partial backend configuration: the address and the token come at init, from
# the pipeline. What configures the backend is here; what authorises it is not.
terraform {
  backend "http" {
    lock_method    = "POST"
    unlock_method  = "DELETE"
    retry_wait_min = 5
  }
}
