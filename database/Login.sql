DROP TABLE IF EXISTS LOGIN CASCADE;

CREATE TABLE LOGIN(
                          IdLogin SERIAL,
                          Mdp VARCHAR(255),
						  MailLogin VARCHAR(50),
                          PRIMARY KEY(IdLogin)
);

