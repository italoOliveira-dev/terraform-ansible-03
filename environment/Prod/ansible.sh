#! /bin/bash

cd /home/ubuntu
sudo apt update
sudo apt install software-properties-common
sudo add-apt-repository --yes --update ppa:ansible/ansible
sudo apt install -y ansible
tee -a playbook.yml > /dev/null <<EOT
- hosts: localhost
  tasks:

  - name: Instalando o python3, virtualenv
    apt:
      name:
      - python3
      - virtualenv
      update_cache: true
    become: true

  - name: Fazer o clone do projeto no github
    git:
      repo: https://github.com/guilhermeonrails/clientes-leo-api.git
      dest: /home/ubuntu/tcc
      version: master
      force: yes
  
  - name: Instalando setuptools do python3
    pip:
      virtualenv: /home/ubuntu/tcc/venv
      name: setuptools

  - name: Instalando dependencias com pip
    pip:
      virtualenv: /home/ubuntu/tcc/venv
      requirements: /home/ubuntu/tcc/requirements.txt

  - name: Alterando hosts do settings
    lineinfile: 
      path: /home/ubuntu/tcc/setup/settings.py
      regexp: 'ALLOWED_HOSTS'
      line: 'ALLOWED_HOSTS = ["*"]'
      backrefs: yes
  
  - name: Configurando o banco de dados
    shell: '. /home/ubuntu/tcc/venv/bin/activate; python3 /home/ubuntu/tcc/manage.py migrate'

  - name: Carregando dados iniciais
    shell: '. /home/ubuntu/tcc/venv/bin/activate; python3 /home/ubuntu/tcc/manage.py loaddata clientes.json'
  
  - name: Iniciando servidor
    shell: '. /home/ubuntu/tcc/venv/bin/activate; nohup python3 /home/ubuntu/tcc/manage.py runserver 0.0.0.0:8000 &'
EOT
ansible-playbook playbook.yml