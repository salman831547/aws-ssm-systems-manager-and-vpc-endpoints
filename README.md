# aws-ssm-systems-manager-and-vpc-endpoints

📂 The Complete Folder Structure
This structure keeps things organized. We separate the "Blueprints" (Infrastructure Modules) from the "Construction Site" (Composition).

.
├── composition                  # The "Construction Site" (Where we build)
│   ├── main.tf                  # The Master Plan (calls the blueprints)
│   ├── variables.tf             # The Settings (Region, Names, Passwords)
│   └── outputs.tf               # The Results (Connection commands)
│
└── infrastructure-modules       # The "Blueprints" (Reusable code)
    ├── networking               # Blueprint for Roads & Buildings (VPC)
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── security                 # Blueprint for ID Badges (IAM)
    │   ├── main.tf
    │   └── outputs.tf           # (No variables needed here)
    ├── compute                  # Blueprint for Computers (EC2)
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── database                 # Blueprint for Storage (RDS)
        ├── main.tf
        ├── variables.tf
        └── outputs.tf

create folder structure using command ------

mkdir -p composition infrastructure-modules/{compute,database,networking,security} && touch composition/{main.tf,outputs.tf,variables.tf} infrastructure-modules/{compute,database,networking,security}/{main.tf,outputs.tf,variables.tf}

install session manager plugin -------------

curl "https://s3.amazonaws.com/session-manager-downloads/plugin/latest/ubuntu_64bit/session-manager-plugin.deb" -o "session-manager-plugin.deb"

sudo dpkg -i session-manager-plugin.deb

session-manager-plugin --version

connection to private ec2 instance ------------ exit and run port forwording command

aws ssm start-session --target i-08dd3403047233baf

start ssm session with port forwarding--------------

aws ssm start-session --target i-08dd3403047233baf --document-name AWS-StartPortForwardingSessionToRemoteHost --parameters '{"host":["student-project-db.cav0ssue6qhk.us-east-1.rds.amazonaws.com"],"portNumber":["3306"],"localPortNumber":["3306"]}'

keep the tunnel open on the current terminal and open new termial or sql client like dbever to connect to mysql ----

mysql -h 127.0.0.1 -P 3306 -u admin -p
