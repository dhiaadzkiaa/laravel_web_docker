pipeline {
  agent any

  environment {
    DOCKERHUB_REPO = credentials('DOCKERHUB_REPO') ?: "${DOCKERHUB_REPO}"
    DOCKERHUB_CREDENTIALS = 'dockerhub-credentials' // Create in Jenkins: username/password or token
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Build Docker Image') {
      steps {
        script {
          dockerImage = docker.build("${env.DOCKERHUB_REPO}:${env.BUILD_NUMBER}")
        }
      }
    }

    stage('Push to Docker Hub') {
      steps {
        withCredentials([usernamePassword(credentialsId: "${env.DOCKERHUB_CREDENTIALS}", passwordVariable: 'PASS', usernameVariable: 'USER')]) {
          script {
            docker.withRegistry("https://registry.hub.docker.com", "${env.DOCKERHUB_CREDENTIALS}") {
              dockerImage.push()
              dockerImage.push('latest')
            }
          }
        }
      }
    }
  }

  post {
    always {
      cleanWs()
    }
  }
}