DROP TABLE IF EXISTS LOGIN CASCADE;

CREATE TABLE LOGIN(
                          IdLogin INT,
                          Mdp VARCHAR(255),
			  MailLogin VARCHAR(50),
                          PRIMARY KEY(IdLogin)
);