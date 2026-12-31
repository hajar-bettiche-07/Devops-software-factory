# Journal d'avancement d'Amina
Responsable : Gitea, Nexus, Elasticsearch, rôles Ansible (services), kubeadm, Traefik, Flux, Flagger

## 2026-11-21 : Mise en place de l'environnement
- Installation et configuration de Git (identité : Amina El Korty)
- Clonage du dépôt partagé Devops-software-factory
- Création de la branche de travail `feature/ansible-gitea`
- Ajout du `.gitignore` : protège les secrets (Ansible Vault, clés, .env),
  l'état Terraform et les gros fichiers (ISO, disques de VM)

  ## 2026-11-21 : Réseau du site A
- Vérification : virtualisation AMD-V activée, 32 Go RAM, Ryzen 7 4800H (8 cœurs)
- Téléchargement d'Ubuntu Server 24.04.4 LTS
- Création du réseau privé hôte VirtualBox 192.168.60.0/24 sans DHCP
  (site B Proxmox = 192.168.56.0/24, plages différentes pour Tailscale)
- Script : site-a/virtualbox/01-create-network.ps1

| Machine | IP |
|---|---|
| PC Windows | 192.168.60.1 |
| ansible-control | 192.168.60.10 |
| gitea | 192.168.60.11 |
| nexus | 192.168.60.12 |
| elasticsearch | 192.168.60.13 |



## 2026-11-21 : VM ansible-control
- Script réutilisable site-a/virtualbox/02-create-vm.ps1 (paramètres : nom, RAM, CPU, disque)
- VM ansible-control : Ubuntu Server 24.04.4 LTS, 4 Go RAM, 2 CPU, 25 Go
- Réseau : enp0s3 NAT (Internet) + enp0s8 IP fixe 192.168.60.10/24 (netplan)
- Problème rencontré : clavier AZERTY dans la console VirtualBox (chiffres non saisis)
  → contourné en administrant la VM en SSH depuis le terminal Windows
- OpenSSH installé et activé (nécessaire pour Ansible)
- Mises à jour de sécurité appliquées
- Tests : ping et SSH depuis Windows vers 192.168.60.10 OK, accès Internet OK
## 2026-11-21 : Rôle Ansible Gitea, testé avec Molecule
- Projet Ansible : ansible.cfg, inventaire du site A (groupes control, gitea, nexus,
  elasticsearch), group_vars, versions figées dans ansible/requirements.txt
- Rôle gitea : binaire officiel 1.26.1 vérifié par SHA256, utilisateur système `git`
  non-root, SQLite, templates app.ini et systemd, handler de redémarrage, healthcheck
- Sécurité : secrets générés sur le serveur (jamais dans Git), app.ini en lecture seule
  pour Gitea
- Molecule (conteneur Ubuntu 24.04 avec systemd) : converge OK, idempotence OK
  (changed=0 au 2e passage), verify OK (service actif, API 1.26.1, permissions)
- ansible-lint : profil production
- Problème résolu : Gitea plantait au démarrage (JWT_SECRET manquant, il voulait
  l'écrire dans app.ini). Diagnostic via journalctl, puis secret généré par Ansible
  comme les autres, sans affaiblir les permissions.
- Preuve du test Molecule : docs/preuves/molecule-gitea.log

## 2026-11-21 : VM gitea-01 créée automatiquement et Gitea déployé
- Image cloud officielle Ubuntu 24.04 + seed cloud-init (make-seed.sh) : hostname,
  IP fixe 192.168.60.11, utilisateur sans mot de passe, accès par clé SSH dédiée à Ansible
- Script Windows 03-create-cloud-vm.ps1 : copie de l'image, disque 20 Go, seed, démarrage headless
- Aucune saisie manuelle : Ansible joint la VM dès son premier démarrage
- Playbook playbooks/gitea.yml : 1er lancement changed=12, 2e lancement changed=0
- Gitea accessible sur http://192.168.60.11:3000

## 2026-11-22 : Rôle Ansible Nexus, testé avec Molecule
- PR #1 (rôle Gitea + site A) fusionnée dans main, après résolution d'un conflit sur .gitignore
- Rôle nexus : Nexus Repository CE 3.98.3-01 (archive vérifiée SHA256), Java 21 (apt),
  utilisateur `nexus` non-root, mémoire JVM en variables, lien symbolique par version
  (mise à jour et retour arrière), service systemd, healthcheck sur /service/rest/v1/status
- Molecule : prepare, converge, idempotence, verify OK (service actif, écritures acceptées,
  admin.password généré, bonne version)
- Problème résolu : l'installation de Java échouait dans l'image Docker minimale
  (/usr/share/man absent). Corrigé dans molecule/default/prepare.yml, sans toucher au rôle.
- Preuve : docs/preuves/molecule-nexus.log

## 2026-11-22 : Rôle Ansible Elasticsearch, testé avec Molecule
- PR #2 (rôle Nexus) fusionnée dans main
- Rôle elasticsearch : Elasticsearch 9.4.3 depuis le dépôt APT officiel d'Elastic
  (signature GPG, deb822), version figée, vm.max_map_count=262144 (sysctl),
  nœud unique, mémoire JVM en variable, healthcheck sur l'état du cluster
- ansible-lint (profil production) : variables préfixées par le nom du rôle (elasticsearch_)
- Molecule : prepare, converge (changed=8), idempotence (changed=0), verify OK, avec un
  test fonctionnel : indexation d'un document puis recherche
- Limite connue : sécurité X-Pack désactivée (réseau privé), prévue en semaine 3 avec SOPS
- Preuve : docs/preuves/molecule-elasticsearch.log

## 2026-11-22 : Site A complet (Gitea, Nexus, Elasticsearch sur VM)
- VM nexus-01 (192.168.60.12, 4 Go) et es-01 (192.168.60.13, 4 Go) créées par cloud-init
- Problème : la 2e copie de l'image cloud échouait (UUID incohérent dans le registre
  VirtualBox) et le script continuait quand même, en démarrant une VM sans disque.
  Corrigé : closemedium avant/après la copie, arrêt à la première erreur (PR #4)
- Problème : délai réseau dépassé au téléchargement de Nexus. Corrigé : timeout de 120 s
  et 3 réessais automatiques ; la relance a repris là où elle s'était arrêtée (idempotence)
- Playbook principal playbooks/site.yml : une commande déploie toute l'usine du site A
- 1er déploiement : failed=0 sur les 3 serveurs ; 2e passage : changed=0 (idempotence)
- Accès : Gitea :3000, Nexus :8081, Elasticsearch :9200
- Preuves : docs/preuves/deploiement-site-a*.log



## 2026-11-23 : Site B, installation de Proxmox VE
- Diagnostic : Hyper-V actif sous Windows (HypervisorPresent=True) empêchait la
  virtualisation imbriquée, cause du blocage de Proxmox chez Hajar
- Hyper-V désactivé (bcdedit + Intégrité de la mémoire), vérifié : HypervisorPresent=False
- VM Proxmox créée par script (site-b/virtualbox/04-create-proxmox-vm.ps1) :
  12 Go RAM, 6 cœurs, 120 Go, virtualisation imbriquée
- Proxmox VE 9.2.2 installé : 192.168.56.10, pont vmbr0, NAT vers nic1 pour Internet
- Virtualisation imbriquée vérifiée dans Proxmox : vmx/svm = 6 (KVM disponible)
- Dépôts enterprise désactivés, no-subscription ajouté, système mis à jour (noyau 7.0.14)
- Utilisateur terraform@pve + token API pour le Terraform de Hajar (secret hors Git)
- Configuration réseau versionnée : site-b/proxmox/interfaces



## 2026-11-24 : Réseau hybride Tailscale (avec Hajar)
- Tailscale installé sur Proxmox (pve-site-b) et ansible-control (ansible-control-site-a)
- Routeurs de sous-réseau : 192.168.56.0/24 (site B) et 192.168.60.0/24 (site A),
  routes approuvées, expiration des clés désactivée, tailnet partagé avec Hajar
- Hajar accède à Proxmox et au site A depuis chez elle
- Comptes Proxmox : root réservé, compte nominatif hajar@pve (PVEAdmin),
  token terraform@pve!tf pour Terraform (moindre privilège)
- Stockage local : contenus snippets et import activés pour les templates cloud-init




## 2026-11-24 : Semaine 2, tests de conformité InSpec (site A)
- Installation de Cinc Auditor 7.3.4 (distribution open source d'InSpec) sur ansible-control
- Profil `tests/inspec/gitea` : 6 contrôles (binaire, utilisateur dédié, service, port 3000, configuration sécurisée, API de santé)
- Exécution par SSH sur gitea-01 : 6/6 contrôles OK, 11/11 tests OK (preuve : `docs/preuves/inspec-gitea.log`)



- Profil `tests/inspec/nexus` : 7 contrôles (Java 21, installation, utilisateur dédié, service, LimitNOFILE, port 8081, API de statut) : 7/7 OK (preuve : `docs/preuves/inspec-nexus.log`)



- Profil `tests/inspec/elasticsearch` : 6 contrôles (version figée 9.4.3, vm.max_map_count, nom du cluster, service, port 9200, santé du cluster) : 6/6 OK (preuve : `docs/preuves/inspec-elasticsearch.log`)
- Bilan site A : 19 contrôles de conformité, tous OK



## 2026-11-25 : Cluster kubeadm sur VirtualBox (début)
- Choix avec Hajar : cluster kubeadm sur VirtualBox (Proxmox reste pour k3s et Jenkins)
- 2 VMs créées par le script cloud-init : k8s-cp-01 (192.168.60.21) et k8s-worker-01 (192.168.60.22), 2 CPU et 3 Go de RAM chacune
- Inventaire : groupes k8s_control_plane, k8s_workers, k8s_cluster
- Rôle Ansible `k8s_node` : swap off, modules overlay/br_netfilter, sysctl, containerd 2.4.2 (cgroup systemd), kubelet/kubeadm/kubectl v1.36.7 bloqués (hold), node-ip sur le réseau privé
- ansible-lint : Passed (profil production) ; playbook idempotent (changed=0 au 2e passage)
- Rôles `k8s_control_plane` (kubeadm init, kubeconfig, Flannel v0.28.9 forcé sur enp0s8, jeton de jonction 1 h) et `k8s_worker` (kubeadm join)
- Résultat : 2 nœuds Ready (v1.36.7), INTERNAL-IP sur le réseau privé, tous les pods système Running ; playbook idempotent
- Rôle `k8s_traefik` : Helm v4.2.2 (vérifié par sha256), chart Traefik 41.3.0 en NodePort (30080/30443), mise à jour seulement si la version ou les valeurs changent (idempotent)
- Test : application whoami (2 replicas) publiée par un Ingress `whoami.local` ; requête OK via Traefik et répartition de charge entre les 2 pods

## 2026-11-25 : GitOps avec Flux sur le cluster kubeadm
- Rôle `k8s_flux` : CLI Flux v2.9.4 (checksum vérifié), contrôleurs installés seulement si absents ou autre version, synchronisation GitRepository + Kustomization
- Accès au dépôt privé par une deploy key SSH en lecture seule, limitée à ce dépôt (moindre privilège) ; clé privée jamais dans Git
- Dossier `gitops/kubeadm/` : la démo whoami est maintenant déployée par Flux (plus de kubectl apply manuel)
- Preuve de sécurité : sans la deploy key, Flux est refusé par GitHub (unable to authenticate)



## 2026-11-26 : Flux opérationnel + correction DNS
- Deploy key ajoutée par Hajar (lecture seule) ; Flux synchronise `gitops/kubeadm` : source et kustomization READY
- Incident : depuis le réseau de l'école, Flux résolvait github.com vers 195.154.179.210
- Diagnostic couche par couche : réseau OK, DNS du nœud OK, mais le pod avait `search ... access.network` et `ndots:5` → `github.com.access.network` résolu par le portail du réseau (wildcard)
- Cause : le DHCP NAT de VirtualBox transmet le domaine du réseau du PC (enp0s3)
- Correction dans le rôle `k8s_node` : netplan `dhcp4-overrides: use-domains: false` sur la carte NAT ; cluster indépendant du réseau d'accueil
- Démo GitOps : `replicas: 2 → 3` dans Git (PR fusionnée) → Flux applique le commit, 3e pod créé sans kubectl
- Démo auto-réparation : `kubectl scale --replicas=1` à la main → Flux détecte la dérive et revient à 3 pods

## 2026-11-26 : Blue/green avec Flagger + tests de charge JMeter
- Flagger 1.45.0 et loadtester 0.39.0 installés par Flux (HelmRelease), fournisseur `kubernetes` (blue/green natif ; Traefik n'est supporté que pour le canary)
- whoami en blue/green : ressource `Canary`, test d'acceptation (pre-rollout) + test de charge `hey` (rollout), 4 analyses de 30 s, retour arrière après 2 échecs
- JMeter 5.6.3 installé par le rôle Ansible `jmeter` ; plan `tests/jmeter/bluegreen-whoami.jmx` (5 utilisateurs en continu via Traefik)
- Bascule 1 (blue → green) : 6 600 requêtes, 2 erreurs 502 à la seconde de la promotion
- Analyse : l'ancien pod s'arrêtait avant d'être retiré des listes de Traefik/kube-proxy
- Correctif : `preStop sleep 5 s` (arrêt gracieux)
- Bascule 2 (green → blue) : 9 426 requêtes, **0 erreur** → déploiement sans interruption de service
- Preuves : `docs/preuves/jmeter/` (résultats .jtl + rapports HTML avant/après)



## 2026-11-26 : SOPS (avec Hajar)
- Rôle Ansible `sops_tools` : SOPS 3.13.3 (checksum vérifié) + age sur ansible-control
- 3 clés age : Amina, Hajar, cluster kubeadm ; clés privées jamais dans Git (`~/.config/sops/age/`, `%APPDATA%\sops\age\`)
- `.sops.yaml` : chiffrement automatique des fichiers `gitops/*.sops.yaml`, uniquement les valeurs `data`/`stringData`
- Flux : secret `sops-age` créé par le rôle `k8s_flux`, `decryption: provider: sops` dans la Kustomization
- Démo : `demo-secret.sops.yaml` chiffré dans Git (illisible sur GitHub), déchiffré par Flux dans le cluster
- Ajout de Hajar par `sops updatekeys` (sans partage de clé privée) ; Hajar déchiffre depuis son PC



## 2026-11-26 : Finalisation du template Proxmox 9000 (pour Hajar)
- Diagnostic : cloud-init désactivé, sudo avec mot de passe, compte ubuntu sans mot de passe (NP), fichiers de l'installateur bloquant le réseau cloud-init, IP 192.168.56.20 figée
- Corrections sans GRUB via l'agent QEMU (`qm guest exec`) : cloud-init réactivé, sudoers NOPASSWD, compte verrouillé (clé SSH uniquement), nettoyage (machine-id, clés SSH hôte, cache apt)
- Proxmox : ISOs retirées, lecteur cloud-init (ide2), boot scsi0, `qm template 9000`
- Test : clone lié 9100 en 192.168.56.30 → cloud-init done, SSH par clé, sudo, DNS, HTTPS et apt OK ; clone supprimé
- Reste (Hajar) : pousser les fichiers Packer et y reporter les corrections

## 2026-12-28 : Registre Docker Nexus pour le pipeline
- Configuration de Nexus par son API REST, pilotée par Ansible (rôle `nexus`, tâches `configure.yml`, activées par `nexus_configure`) : mot de passe admin initial remplacé, licence Community Edition acceptée, realm `DockerToken`, dépôt `docker-hosted` (HTTP, port 8082), rôle `docker-push` et compte `jenkins`
- Secrets : mots de passe générés au hasard, chiffrés avec ansible-vault (`group_vars/nexus/vault.yml`) ; mot de passe du vault hors du dépôt
- Tests : sans identifiants → 401, avec `jenkins` → 200 ; image publiée avec skopeo (`demo/whoami:v1.11.0`) ; playbook idempotent
- Cluster kubeadm : `config_path` de containerd (vide par défaut en 2.x) réglé sur `/etc/containerd/certs.d`, et `hosts.toml` HTTP pour le registre → un pod télécharge son image depuis Nexus (`Successfully pulled image`)
- Incident 1 : carte réseau e1000 du worker bloquée (`Tx Unit Hang`) après reprise d'un état sauvegardé → reset de la VM
- Incident 2 : Nexus relancé automatiquement par needrestart après des mises à jour de sécurité → exclusion de Nexus dans needrestart

## 2026-12-30 — Intégration Jenkins → Nexus : diagnostic et compte k8s-pull

**Contexte :** premier push de l'image PetClinic depuis le Jenkins de Hajar (site B) vers Nexus (site A).

**Incidents et diagnostic :**
- Route Tailscale du site A annoncée mais pas approuvée (`PrimaryRoutes = None`) → approuvée par Hajar, administratrice du tailnet.
- Push en HTTP 500 sur des couches de 40 à 60 Mo : disque, blob store, mémoire et service OK. `request.log` montre environ 3 minutes par requête, et `tailscale ping` affiche `via DERP(mad)` → relais lent, pas de connexion directe (double NAT VirtualBox + box).
- Build #6 SUCCESS sans image dans Nexus : aucun PUT dans `request.log` → le push n'a jamais atteint Nexus.
- Build #7 en 401 : realm DockerToken actif, compte jenkins actif avec le privilège `nx-repository-view-docker-docker-hosted-*`, login de référence en 200 → la valeur du credential Jenkins était différente.

**Changements (branche `feature/nexus-k8s-pull`) :**
- Rôle Nexus `docker-pull` (privilèges `read` et `browse`) et compte `k8s-pull` pour Kubernetes : pull 200, push refusé en 403.
- Rotation du mot de passe jenkins (il était apparu en partie sur une capture), régénéré avec `openssl rand` et stocké dans ansible-vault.
- Rotation idempotente : Ansible teste la connexion au registre et ne change le mot de passe que s'il reçoit 401. Premier passage `changed=3`, second passage `changed=0`.

**Validé :** pull de `petclinic:4` depuis k8s-worker-01 en 8 s, application démarrée en 11 s, `/actuator/health` → UP (groupes liveness et readiness).

**Leçons :**
- Un build SUCCESS ne prouve pas la livraison : vérifier côté destination.
- Ne jamais faire de capture de la sortie de `ansible-vault view`.

## 2026-12-30/31 — PetClinic en GitOps et blue/green validé

**GitOps PetClinic (PR #29)** : `gitops/kubeadm/petclinic/` contient le namespace, le Deployment (sans Service ni replicas, gérés par Flagger), les sondes Actuator, le Canary blue/green, l'Ingress `petclinic.local` et le secret `nexus-pull` (compte k8s-pull en lecture seule, chiffré avec SOPS/age). Flux a appliqué `main@06014770`, et Flagger est passé à `Initialized`.

**Accès** : `curl -H "Host: petclinic.local" http://192.168.60.22:30080/` → 200 (NodePort Traefik 30080).

**Réseau inter-sites** : le push de Jenkins coupait en EOF sur le relais Tailscale DERP. La carte NAT d'ansible-control est passée en mode pont (Wi-Fi) → connexion Tailscale directe (`via 41.140.155.162:19910`, 37 ms) → push de `petclinic:9`, `:11` et `:12` réussi. Limite : le pont Wi-Fi peut lâcher (box injoignable) ; correctif : `setlinkstate1 off/on` ou retour en NAT.

**Blue/green 1 (PR #30, 4 → 9)** : Progressing 00:07:00 → Promoting 00:10:00 → Finalising → Succeeded 00:11:00. HTTP 200 en continu. Digest en production `fadd56e7…` = celui du build #9.

**Blue/green 2 (commit 0f1dd30, 9 → 12)** : Flux a appliqué `main@0f1dd306` en ~1 min, Progressing 16:52:50 → Succeeded 16:56:50. HTTP 200 en continu. Digest en production `716aba61…`.

**Reste à faire** : le commit automatique par Jenkins (stage Update GitOps Manifest en échec : `sshagent` → `error in libcrypto`, format de la clé privée dans le credential).
