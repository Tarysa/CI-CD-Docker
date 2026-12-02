pipeline {
  agent any
  
  environment {
    IMAGE_NAME = 'myapp'
    REGISTRY = 'myregistry.com'
    REGISTRY_CREDENTIAL = 'docker-registry-credentials'
  }
  
  stages {
    stage('Build Test Image') {
      steps {
        script {
          docker.build("${IMAGE_NAME}:test", "--target test .")
        }
      }
    }
    
    stage('Run Tests') {
      steps {
        script {
          docker.image("${IMAGE_NAME}:test").inside {
            sh 'npm test'
          }
        }
      }
    }
    
    stage('Security Scan') {
      steps {
        script {
          def prodImage = docker.build("${IMAGE_NAME}:${env.BUILD_ID}", "--target production .")
          sh "docker run --rm aquasec/trivy image ${IMAGE_NAME}:${env.BUILD_ID}"
        }
      }
    }
    
    stage('Push to Registry') {
      when {
        branch 'main'
      }
      steps {
        script {
          docker.withRegistry("https://${REGISTRY}", REGISTRY_CREDENTIAL) {
            def image = docker.image("${IMAGE_NAME}:${env.BUILD_ID}")
            image.push()
            image.push('latest')
          }
        }
      }
    }
    
    stage('Deploy') {
      when {
        branch 'main'
      }
      steps {
        sh '''
          ssh deploy@server "docker pull ${REGISTRY}/${IMAGE_NAME}:${BUILD_ID} && \
                             docker-compose up -d"
        '''
      }
    }
  }
  
  post {
    always {
      sh 'docker system prune -f'
    }
  }
}
