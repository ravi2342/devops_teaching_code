# Ansible Practice Guide — EC2 Control Node + Managed Node

This guide explains how to practice Ansible using two EC2 instances:
one **control node** (where Ansible is installed) and one **managed node**
(where the playbook [website.yml](./website.yml) gets applied).

```
Your Laptop ──SSH──> Control Node (Ansible) ──SSH──> Managed Node (httpd website)
```

> Ansible is **agentless**: only the control node needs Ansible installed.
> Managed nodes just need SSH + Python (both come with EC2 by default).

---

## 1. Prerequisites

| Item | Detail |
|------|--------|
| 2 EC2 instances | Prefer **Amazon Linux 2023** (playbook uses `dnf` + `httpd`) |
| Key pair | A `.pem` key attached to both instances |
| Security group | Port **22** open: laptop → control node, control node → managed node. Port **80** open on managed node (to view the website) |
| Same VPC | So the nodes can talk over **private IPs** |

**Security group tip:** use one SG for both instances and add an inbound
rule allowing SSH where the *source is the SG's own ID*. That lets the
two instances SSH to each other.

---

## 2. Install Ansible on the control node

SSH into the control node from your laptop:

```bash
ssh -i ~/.ssh/your-key.pem ec2-user@<CONTROL_PUBLIC_IP>
```

Install Ansible:

```bash
# Amazon Linux 2023
sudo dnf install -y ansible

# Ubuntu
sudo apt update && sudo apt install -y ansible

ansible --version
```

---

## 3. Set up SSH: control node → managed node

### Option A — reuse the AWS `.pem` key (quickest)

```bash
# From your laptop: copy the key to the control node
scp -i ~/.ssh/your-key.pem ~/.ssh/your-key.pem ec2-user@<CONTROL_PUBLIC_IP>:~/.ssh/

# On the control node
chmod 400 ~/.ssh/your-key.pem
ssh -i ~/.ssh/your-key.pem ec2-user@<MANAGED_PRIVATE_IP>   # test
```

### Option B — generate a dedicated key (cleaner / more real-world)

```bash
# On the control node
ssh-keygen -t ed25519          # accept defaults, no passphrase
cat ~/.ssh/id_ed25519.pub      # copy the output
```

```bash
# From your laptop: append the public key to the managed node
ssh -i ~/.ssh/your-key.pem ec2-user@<MANAGED_PUBLIC_IP> \
  "echo '<PASTE_PUBLIC_KEY>' >> ~/.ssh/authorized_keys"
```

```bash
# On the control node: passwordless SSH now works
ssh ec2-user@<MANAGED_PRIVATE_IP>
```

---

## 4. Create the inventory

On the control node, create `inventory.ini`:

```ini
[dev]
managed1 ansible_host=<MANAGED_PRIVATE_IP> ansible_user=ec2-user

[test]
managed1 ansible_host=<MANAGED_PRIVATE_IP> ansible_user=ec2-user
```

If you used **Option A**, add this to each host line:

```ini
ansible_ssh_private_key_file=~/.ssh/your-key.pem
```

> `website.yml` targets two groups (`dev` and `test`), which is why the
> inventory defines both. In this practice setup they point to the same host.

Optional: skip the host-key fingerprint prompt while practicing:

```bash
export ANSIBLE_HOST_KEY_CHECKING=False
```

---

## 5. Copy the playbook & test connectivity

```bash
# From your laptop
scp -i ~/.ssh/your-key.pem website.yml ec2-user@<CONTROL_PUBLIC_IP>:~/

# On the control node — should return "pong"
ansible -i inventory.ini all -m ping
```

---

## 6. Run the playbook

```bash
ansible-playbook -i inventory.ini website.yml
```

Useful flags:

| Flag | Purpose |
|------|---------|
| `--check` | Dry run (no changes made) |
| `--diff` | Show what changed in files |
| `-v` / `-vvv` | Verbose output for debugging |
| `--limit dev` | Run only against the `dev` group |
| `--syntax-check` | Validate playbook syntax only |

---

## 7. Verify

```bash
# From the control node
curl http://<MANAGED_PRIVATE_IP>/
```

Or open `http://<MANAGED_PUBLIC_IP>/` in your browser (needs port 80
open to your IP). You should see:

```
Deployed by Ansible on managed1
```

---

## 8. What the playbook does

[website.yml](./website.yml) contains three plays:

1. **Deploy a static website** (`hosts: dev`)
   - Installs `httpd` via `dnf`
   - Starts and enables the service
   - Writes `/var/www/html/index.html`
   - Verifies `http://localhost/` returns HTTP 200
2. **Create an empty file** (`hosts: dev`)
   - Touches `/tmp/empty_file`
   - Creates `/tmp/directory_tree` owned by `ec2-user:jyothi`
3. **Variables play** (`hosts: test`)
   - Creates `/tmp/file` and `/tmp/directory` using variables

### ⚠️ Known gotchas before running

- **Single YAML document:** an Ansible playbook must be one YAML document
  (a list of plays). Remove the extra `---` separators between plays in
  `website.yml` — keep only the one at the top of the file.
- **`group: jyothi`** must exist on the managed node, or the task fails.
  Either create it first with the `ansible.builtin.group` module, or remove
  the `owner`/`group` lines.
- **OS matters:** `dnf`/`httpd` work on Amazon Linux/RHEL. On Ubuntu use
  `apt`/`apache2` and user `ubuntu` instead of `ec2-user`.

---

## 9. Handy ad-hoc commands

```bash
ansible -i inventory.ini all -m ping                          # connectivity
ansible -i inventory.ini dev -m setup                         # gather facts
ansible -i inventory.ini dev -a "uptime"                      # run a command
ansible -i inventory.ini dev -b -m service -a "name=httpd state=restarted"
ansible-inventory -i inventory.ini --list                     # view inventory
```

---

## 10. FAQ

**Do I need Ansible on the managed node?**
No. Only SSH access and Python (preinstalled on EC2 AMIs).

**Can I run the playbook from my laptop instead of a control node EC2?**
Yes — as long as the managed node has a public IP and port 22 is open to
your IP. A control node inside the VPC is only required when managed
nodes are in private subnets.

**Why private IPs in the inventory?**
Control → managed traffic stays inside the VPC: faster, free, and works
even if the managed node has no public IP.
