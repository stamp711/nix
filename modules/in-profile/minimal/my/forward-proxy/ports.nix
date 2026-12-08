{
  sshPort = 58023; # SSH ingress on the host, forwarded to VM port 22
  proxyPort = 6150; # Tinyproxy listener on the VM's loopback, not the client's local port
}
