# Hybrid Cloud DevOps Software Factory

> **Infrastructure as Code | CI/CD | Kubernetes | GitOps | Automation | Hybrid Infrastructure**

A multi-site DevOps platform designed to automate infrastructure provisioning, application delivery, configuration management, and deployment workflows across a hybrid environment.

This project demonstrates the implementation of a DevOps software factory connecting two sites through a private network, combining Infrastructure as Code, configuration automation, continuous integration, containerization, Kubernetes orchestration, and GitOps-based deployment.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Objectives](#objectives)
- [Architecture](#architecture)
- [Technology Stack](#technology-stack)
- [Repository Structure](#repository-structure)
- [Implemented Workflows](#implemented-workflows)
- [Application Delivery Pipeline](#application-delivery-pipeline)
- [GitOps Deployment](#gitops-deployment)
- [Security Approach](#security-approach)
- [Validation and Current Status](#validation-and-current-status)
- [Limitations and Improvements](#limitations-and-improvements)
- [Getting Started](#getting-started)
- [Contributors](#contributors)
- [Academic Context](#academic-context)

---

## Project Overview

The Hybrid Cloud DevOps Software Factory aims to build a reproducible and automated infrastructure for deploying and managing applications across two interconnected sites.

The platform follows a modular approach:

- **Site A:** Hosts shared services and application delivery components.
- **Site B:** Provides the virtualization and Kubernetes infrastructure used for application deployment.
- **Hybrid connectivity:** Enables communication between the two environments.
- **Automation:** Uses Infrastructure as Code and configuration management to reduce manual operations.
- **CI/CD:** Automates application validation, quality analysis, container image creation, and publication.
- **GitOps:** Uses a declarative deployment workflow to synchronize Kubernetes workloads with their Git repository configuration.

The project uses Spring PetClinic as the application used to demonstrate the software delivery lifecycle.

## Objectives

The main objectives are:

1. Design a hybrid, multi-site infrastructure.
2. Automate virtual machine provisioning using Terraform and Packer.
3. Automate system configuration and service deployment using Ansible.
4. Establish secure connectivity between the two sites.
5. Implement a Jenkins-based CI pipeline.
6. Integrate automated testing and static code analysis.
7. Build and publish container images to a private registry.
8. Deploy containerized applications on Kubernetes.
9. Implement GitOps-based synchronization and deployment.
10. Improve reproducibility, security, and operational reliability.

---

## Architecture

The platform is organized around two sites connected through a private network.

### Logical architecture

```text
                         HYBRID DEVOPS PLATFORM
                                  |
                    +-------------+-------------+
                    |                           |
                SITE A                       SITE B
                    |                           |
          +---------+---------+       +---------+---------+
          |                   |       |                   |
      CI/CD Services      Registry  Virtualization    Kubernetes
          |                   |       |                   |
       Jenkins              Nexus   Proxmox VE            K3s
          |                   |       |                   |
      SonarQube          Docker      Terraform         GitOps
          |              Images      Packer             Flux
          |                   |       |                   |
          +-------------------+-------+-------------------+
                              |
                     Private Connectivity
                              |
                       Application Delivery
                              |
                       Spring PetClinic
```

*The diagram represents the logical organization of the platform. Exact service placement and network configuration are defined in the corresponding project files.*

### Site A – Shared services and CI/CD

Site A groups the services involved in application delivery and platform integration.

Main components include:

- Jenkins for pipeline orchestration.
- SonarQube for static code analysis.
- Nexus Repository for private Docker image storage.
- Git repositories for source code and deployment configuration.
- Supporting automation and integration services.

### Site B – Infrastructure and Kubernetes

Site B provides the infrastructure used to host the application environment.

Main components include:

- Proxmox VE for virtualization.
- Terraform for infrastructure provisioning.
- Packer for virtual machine image preparation.
- Ansible for configuration management.
- K3s for Kubernetes orchestration.
- Flux for GitOps reconciliation.
- Flagger for progressive application rollout.

### Hybrid connectivity

The two sites communicate through a private network connection.

Connectivity is required for:

- Accessing shared services.
- Publishing and retrieving container images.
- Managing infrastructure remotely.
- Synchronizing application deployment configuration.

---

## Technology Stack

| Category | Technologies | Purpose |
|---|---|---|
| Virtualization | Proxmox VE | Virtual machine hosting |
| Infrastructure as Code | Terraform | Infrastructure provisioning |
| Image automation | Packer | VM image preparation |
| Configuration management | Ansible | System and service configuration |
| Automation testing | Molecule | Ansible role testing |
| CI/CD | Jenkins | Pipeline orchestration |
| Code quality | SonarQube | Static code analysis |
| Containerization | Docker | Application packaging |
| Container registry | Nexus Repository | Private image storage |
| Orchestration | Kubernetes / K3s | Container workload management |
| GitOps | Flux CD | Declarative deployment reconciliation |
| Progressive delivery | Flagger | Controlled application rollout |
| Secret management | SOPS / age | Encryption of sensitive configuration |
| Version control | Git / GitHub | Source and configuration management |
| Connectivity | Tailscale | Private inter-site connectivity |

---

## Repository Structure

```text
Devops-software-factory/
│
├── ansible/          # Configuration management and automation
├── backup/           # Backup-related resources
├── docs/             # Project documentation
├── gitops/           # GitOps configuration and application manifests
├── jenkins/          # Jenkins pipelines and CI/CD configuration
├── kubernetes/       # Kubernetes resources and deployment configuration
├── packer/           # VM image preparation
├── security/         # Security-related configuration
├── site-a/           # Site A infrastructure and services
├── site-b/           # Site B infrastructure and services
├── sonarqube/        # SonarQube configuration
├── terraform/        # Infrastructure as Code
├── tests/             # Validation and testing resources
│
├── .gitignore
├── .sops.yaml
└── README.md
```

The repository is organized by technical responsibility to keep infrastructure, automation, CI/CD, security, and deployment configuration modular.

---

## Implemented Workflows

### 1. Infrastructure provisioning

Terraform is used to manage the Site B virtual machine hosted on Proxmox VE.

The `k3s-test` virtual machine is provisioned from an existing Proxmox template.

Key configuration:

| Parameter | Value |
|---|---|
| VM name | `k3s-test` |
| VM ID | `9100` |
| Source template | `9000` |
| IP address | `192.168.56.30` |
| Gateway | `192.168.56.10` |
| DNS | `1.1.1.1` |

Terraform configuration validation was successfully performed.

### 2. Configuration management

Ansible is used to automate system configuration and service management.

The automation repository is organized around reusable roles and playbooks.

Validation activities include:

- Ansible syntax checking.
- Ansible Lint.
- Role-level testing with Molecule.
- Remote execution and configuration troubleshooting.

Molecule testing has been initiated for the Gitea role. The container creation stage succeeded, while the subsequent convergence stage still requires troubleshooting.

### 3. Continuous Integration

Jenkins orchestrates the application build and validation workflow.

The PetClinic pipeline includes:

1. Source code checkout.
2. Maven build.
3. Automated tests.
4. SonarQube analysis.
5. Docker image construction.
6. Publication to the private Nexus registry.

The pipeline has successfully produced and published application images.

### 4. Container image management

Nexus Repository is used as the private Docker registry.

The application image is published using a versioned tag rather than relying on the mutable `latest` tag.

Example image reference:

```text
192.168.60.12:8082/petclinic:<BUILD_NUMBER>
```

This provides traceability between CI builds and deployed application versions.

### 5. Kubernetes deployment

K3s provides the Kubernetes environment used to deploy the application.

The deployment configuration includes:

- Application namespace.
- Kubernetes workload manifests.
- Container image references.
- Registry authentication configuration.
- GitOps synchronization resources.

### 6. GitOps and progressive delivery

Flux monitors the Git repository and reconciles the Kubernetes environment with the declared configuration.

Flagger is integrated into the progressive delivery workflow to manage application rollout.

The application deployment was validated through a successful rollout and an HTTP response check.

---

## Application Delivery Pipeline

The following sequence summarizes the application delivery lifecycle:

```text
Developer
    |
    v
Git Repository
    |
    v
Jenkins Pipeline
    |
    +--> Maven Build
    |
    +--> Automated Tests
    |
    +--> SonarQube Analysis
    |
    +--> Docker Build
    |
    v
Nexus Docker Registry
    |
    v
GitOps Configuration Update
    |
    v
Flux Reconciliation
    |
    v
Kubernetes Deployment
    |
    v
Flagger Progressive Rollout
    |
    v
Application Validation
```

The workflow separates application build and image publication from the declarative deployment process.

---

## GitOps Deployment

The GitOps workflow uses a declarative approach to manage application deployment.

The process is based on:

1. Building and publishing a versioned application image.
2. Updating the image tag in the deployment configuration.
3. Committing the desired configuration to Git.
4. Allowing Flux to detect and reconcile the change.
5. Monitoring the rollout managed by Flagger.
6. Validating application availability.

The PetClinic deployment was validated using a versioned image and a successful rollout.

The automation of the GitOps repository update directly from Jenkins remains an improvement area.

---

## Security Approach

Security is considered throughout the infrastructure and application delivery lifecycle.

Implemented or integrated mechanisms include:

- Private network connectivity between sites.
- SSH-based remote administration.
- Controlled registry access.
- Encrypted GitOps secrets using SOPS and age.
- Versioned container images.
- SonarQube static analysis.
- Separation of application and infrastructure configuration.
- Avoidance of plaintext credentials in Git.

**Important:** Sensitive values such as tokens, passwords, private keys, and registry credentials must never be committed to the repository.

---

## Validation and Current Status

The following table distinguishes validated results from work that still requires additional verification.

| Component | Validation status |
|---|---|
| Terraform configuration | Validation successful |
| Proxmox VM provisioning | Implemented |
| K3s node | Node reached Ready state |
| Jenkins CI pipeline | Build and test workflow executed successfully |
| SonarQube integration | Integrated; quality gate result should be checked per build |
| Docker image publication | Successful publication to Nexus |
| Flux reconciliation | Successfully validated |
| Flagger rollout | Successful rollout observed |
| PetClinic availability | HTTP 200 response observed |
| Ansible syntax checking | Successful on selected playbooks |
| Ansible Lint | Successful on selected playbooks |
| Gitea Molecule convergence | Requires troubleshooting |
| Jenkins automatic GitOps update | Requires completion and validation |
| Backup and restore | Requires documented end-to-end validation |

---

## Limitations and Improvements

Some components require further work before the platform can be considered fully automated and production-ready.

### Jenkins to GitOps automation

The CI pipeline can build and publish the application image, but the automated update of the GitOps repository from Jenkins still requires troubleshooting.

**Improvement:** Review the Jenkins SSH credential configuration, validate key compatibility, and test repository write access independently before integrating the Git push into the pipeline.

### Molecule convergence

The Gitea Molecule scenario successfully creates its test container, but convergence encounters an issue during remote Ansible setup.

**Improvement:** Verify the container's remote user, SSH or connection configuration, Python availability, and temporary directory permissions before investigating the role itself.

### Backup and restore

Backup-related resources are present in the repository, but a complete recovery workflow requires additional evidence.

**Improvement:** Document a backup and restore test, including backup integrity, restoration procedure, and post-restoration service verification.

### End-to-end hybrid validation

Individual components have been tested, but the complete platform should be validated through a documented end-to-end scenario.

**Improvement:** Execute a complete application delivery cycle from source commit to successful Kubernetes deployment, including network, registry, GitOps, and application checks.

---

## Getting Started

### Prerequisites

Before deploying the platform, prepare:

- Access to the Proxmox environment.
- Terraform.
- Packer.
- Ansible.
- Docker.
- Jenkins.
- Kubernetes or K3s.
- Access to the Git repositories.
- Private network connectivity between the required sites.

### Clone the repository

```bash
git clone https://github.com/hajar-bettiche-07/Devops-software-factory.git

cd Devops-software-factory
```

### Explore the project

```bash
ls -la
```

Review the relevant directories before executing any infrastructure or deployment operation.

> **Note:** The project depends on environment-specific configuration, credentials, network access, and infrastructure resources. Adapt the configuration to your environment before running commands. Never commit secrets or private keys.

---

## Contributors

This project was developed collaboratively, with individual responsibilities distributed across infrastructure, automation, CI/CD, and application deployment.

### Hajar Bettiche

Main contributions:

- Terraform-based Site B infrastructure management.
- Proxmox virtual machine provisioning.
- Infrastructure and configuration automation.
- Jenkins CI pipeline implementation and troubleshooting.
- Application build, testing, and container image publication.
- Integration and validation of the application delivery workflow.

### Amina El Korty

Main contributions:

- Site A services and platform configuration.
- Shared infrastructure and automation activities.
- Kubernetes and GitOps deployment configuration.
- Nexus registry integration.
- Application deployment and progressive delivery activities.

### Collaborative work

Both contributors participated in:

- Hybrid architecture integration.
- Inter-site connectivity.
- CI/CD and registry integration.
- GitOps deployment validation.
- End-to-end troubleshooting and testing.

---

## Academic Context

**Institution:** Université Internationale de Rabat (UIR)  
**Project:** Hybrid Cloud DevOps Software Factory  
**Module:** DevOps  
**Supervisor:** Pr. Youssef GAHI  
**Contributors:** Hajar Bettiche and Amina El Korty

---

## Conclusion

This project demonstrates the practical implementation of a hybrid DevOps platform combining Infrastructure as Code, configuration management, CI/CD, containerization, Kubernetes orchestration, and GitOps.

It provides a modular foundation for automating infrastructure and application delivery across multiple sites while highlighting the importance of reproducibility, security, integration testing, and operational validation.

**Repository:** [Devops-software-factory](https://github.com/hajar-bettiche-07/Devops-software-factory)
