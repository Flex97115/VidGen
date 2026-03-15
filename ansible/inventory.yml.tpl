all:
  hosts:
    vidgen-setup:
      ansible_host: ${pod_ip}
      ansible_port: ${pod_ssh_port}
      ansible_user: root
      ansible_ssh_private_key_file: ~/.ssh/vidgen_ed25519
      ansible_ssh_common_args: "-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"