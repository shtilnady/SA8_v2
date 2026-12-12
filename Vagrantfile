Vagrant.configure("2") do |config|
  config.vm.box = "cloud-image/ubuntu-22.04"
  config.vm.box_check_update = false
  config.vm.synced_folder ".", "/vagrant", disabled: true

  nodes = {
    "control"  => { ip: "192.168.56.10", ram: 1536, cpus: 2 },
    "gitlab"   => { ip: "192.168.56.11", ram: 4608, cpus: 2 },
    "runner-1" => { ip: "192.168.56.12", ram: 1024, cpus: 1 },
    "runner-2" => { ip: "192.168.56.13", ram: 1024, cpus: 1 },
    "zabbix"   => { ip: "192.168.56.14", ram: 2048, cpus: 2 }
  }

  nodes.each do |name, cfg|
    config.vm.define name do |node|
      node.vm.hostname = name
      node.vm.network "private_network", ip: cfg[:ip]
      node.vm.provider "virtualbox" do |vb|
        vb.name = "seti-lab8-#{name}"
        vb.memory = cfg[:ram]
        vb.cpus = cfg[:cpus]
        vb.customize ["modifyvm", :id, "--natdnshostresolver1", "on"]
        vb.customize ["modifyvm", :id, "--uartmode1", "disconnected"]
      end
    end
  end
end