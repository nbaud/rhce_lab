# rhce_lab
All you need to follow my RHCE (EX294) labs with me

## Start the lab

Install Vagrant 2.4.9, VirtualBox, and the OpenSSH client on the host. Save the
Rocky Linux 10.2 x86_64 DVD ISO as `~/iso/Rocky-10.2-x86_64-dvd1.iso` so the
`repo` VM can serve BaseOS and AppStream.

From this checkout, run:

```sh
./up.sh
```

This boots and provisions the VMs. It also generates an SSH key as `vagrant`
on `control` and uses its public key to set up `automator` with passwordless
sudo on `node1` through `node5`. The private key stays on `control`. Run the
same command after rebuilding the lab or to set up SSH on an existing lab.

Connect to the controller and check a managed node:

```sh
vagrant ssh control
ssh automator@node1.rhce.test 'sudo -n id -u'
```

On first contact, SSH asks you to confirm the node's host key. The command
should print `0` after you accept it.
