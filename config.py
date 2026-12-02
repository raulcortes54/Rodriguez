class Config:
    SECRET_KEY ='elgruesputoylegustaeljuanpanocha'
    DEBUG = True

class DevelopmentConfig(Config):
        MYSQL_HOST = 'localhost'
        MYSQL_USER = 'root'
        MYSQL_PASSWORD = 'mysql'
        MYSQL_DB = 'pepitos_store'
        MAIL_SERVER         = 'smtp.gmail.com'
        MAIL_PORT           = 587
        MAIL_USE_TLS        = True
        MAIL_USERNAME       = 'b4c0ng0od1234@gmail.com'
        MAIL_PASSWORD       = 'nyraqhbfeqppzukn'
        MAIL_DEFAULT_SENDER = ("Pepito's Store", 'raul.cortes3461@alumnos.udg.mx')

config ={

    'development' : DevelopmentConfig

        }
