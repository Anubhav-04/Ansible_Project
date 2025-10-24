## Create a secret public key 
```bash
ssh-keygen -t ed25519 -C "you@example.com"
cp ~/.ssh/id_ed25519.pub ./id_ed25519.pub
```

## Build the ubuntu image with the help of Dockerfile
```bash
docker build -t ubuntu-ssh:22.04 .  
```
## Build the fedora image with the help of Dockerfile
```bash
docker build -t fedora-ssh:40 .  
```
## Create two instances from the ubuntu image
```bash
docker run -d --name u1 -p 2251:22 ubuntu-ssh:22.04 
docker run -d --name u2 -p 2252:22 ubuntu-ssh:22.04 
docker exec -u dev -i u1 bash -lc 'cat > ~/.ssh/authorized_keys' < ~/.ssh/id_ed25519.pub 
docker exec -u dev -i u1 bash -lc 'chmod 600 ~/.ssh/authorized_keys'
docker exec -u dev -i u2 bash -lc 'cat > ~/.ssh/authorized_keys' < ~/.ssh/id_ed25519.pub 
docker exec -u dev -i u2 bash -lc 'chmod 600 ~/.ssh/authorized_keys'
```
## Created instance of fedora linux distribution
```bash
docker run -d --name fed1 -p 2257:22 fedora-ssh:40 
```
## Now do ssh to both the ubuntu/fedora server
```bash
ssh -p 2251 dev@localhost
ssh -p 2252 dev@localhost
ssh -p 2257 dev@localhost
```

## Run the hosts.ini to check we are able to ping and get response from the server
```bash
ansible -i hosts.ini web -m ping
```

## Now run the ansible_playbook.yml to install the specific configurations
```bash
ansible-playbook -i hosts.ini ansible_playbook.yml
```

## Adhoc commands in ansible
```bash
ansible all -m ping -i hosts.ini   
ansible all -m command -a "df -h" -i hosts.ini # It is not recommended to use command module intead use shell module
ansible all -m shell -a "echo 'Hello from ansible to all servers' > ansible.txt" -i hosts.ini
ansible all -m shell -a "uptime" -i hosts.ini

# Install packages using adhoc commands
ansible all -m package -a "name=apache2 state=present" -i hosts.ini --become
# Copy files to all the servers using copy module
ansible all -m copy -a "src=hosts.ini dest=/tmp" -i hosts.ini

# Create user to all the severs using user module remotely
ansible all -m user -a "name=assar state=present" -i hosts.ini --become

# Changing file ownership remotely to all servers
ansible all -m copy -a "src=hosts.ini dest=/tmp owner=assar" -i hosts.ini --become

# Deleting file remotely from all the servers using file modules
ansible all -m file -a "path=/tmp/hosts.ini state=absent" -i hosts.ini --become

# Using Adhoc commands to check the process and memory usage
ansible all -m shell -a "ps aux --sort=pcpu | head -n 5" -i hosts.ini

# Using Adhoc commands to check the error logs remotely
ansible-demo % ansible all -m shell -a "cat /tmp/error.log" -i hosts.ini --become

ansible-demo % ansible all -m shell -a "grep -A2 Docker /tmp/error.log" -i hosts.ini --become

# Using Adhoc commands to fetch the details of the respective files remotely
ansible-demo % ansible all -m shell -a "ls -lrth /tmp/error.log" -i hosts.ini --become
```