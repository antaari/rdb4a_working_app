-- phpMyAdmin SQL Dump
-- version 5.1.2
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Creato il: Gen 07, 2026 alle 16:57
-- Versione del server: 5.7.24
-- Versione PHP: 8.3.1

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `officina_v5`
--

-- --------------------------------------------------------

--
-- Struttura della tabella `adempimento`
--

CREATE TABLE `adempimento` (
  `id_adempimento` int(100) NOT NULL,
  `id_norma` int(100) NOT NULL,
  `lavoratore_indipendente` int(11) NOT NULL,
  `adempiuta` tinyint(1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `algoritmo`
--

CREATE TABLE `algoritmo` (
  `id_algoritmo` int(100) NOT NULL,
  `nome` varchar(255) NOT NULL,
  `versione` float(10,2) NOT NULL,
  `data_rilascio` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `id_team` int(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

--
-- Trigger `algoritmo`
--
DELIMITER $$
CREATE TRIGGER `create_date` BEFORE INSERT ON `algoritmo` FOR EACH ROW BEGIN
    DECLARE data_team_creazione DATETIME;
    
    -- Eseguiamo il controllo solo se è stato assegnato un team
    IF NEW.id_team IS NOT NULL THEN
        SELECT data_formazione INTO data_team_creazione 
        FROM team 
        WHERE id_team = NEW.id_team;
        
        IF NEW.data_rilascio < data_team_creazione THEN
            SIGNAL SQLSTATE '45000' 
            SET MESSAGE_TEXT = "Errore: L'algoritmo non può essere rilasciato prima della formazione del team!";
        END IF;
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_date` BEFORE UPDATE ON `algoritmo` FOR EACH ROW BEGIN
    -- 1. Dichiarazione della variabile locale
    DECLARE data_team_creazione DATETIME;
    IF NEW.id_team IS NOT NULL THEN
    -- 2. Recupero della data di formazione del team (usando il NEW.id_team)
        SELECT data_formazione INTO data_team_creazione 
        FROM team 
        WHERE id_team = NEW.id_team;

        -- 3. Confronto logico
        IF NEW.data_rilascio < data_team_creazione THEN
            SIGNAL SQLSTATE '45000' 
            SET MESSAGE_TEXT = "Errore: Non puoi aggiornare l'algoritmo con una data di rilascio precedente alla formazione del team!";
        END IF;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Struttura della tabella `borsa_di_studio`
--

CREATE TABLE `borsa_di_studio` (
  `id_borsa` int(100) NOT NULL,
  `nome` varchar(255) NOT NULL,
  `importo` decimal(65,0) NOT NULL,
  `ente` varchar(255) NOT NULL,
  `apertura_bando` datetime(6) NOT NULL,
  `chiusura_bando` datetime(6) NOT NULL,
  `iseeu_max` int(100) DEFAULT NULL,
  `cfu_min` int(100) DEFAULT NULL,
  `id_algoritmo` int(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `dipendente_officina`
--

CREATE TABLE `dipendente_officina` (
  `matricola` varchar(255) NOT NULL,
  `nome` varchar(255) NOT NULL,
  `cognome` varchar(255) NOT NULL,
  `ruolo` enum('back_end','consulente','team_manager','') NOT NULL,
  `imei` int(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `iscrizione`
--

CREATE TABLE `iscrizione` (
  `id_iscrizione` int(100) NOT NULL,
  `id_percorso` varchar(255) NOT NULL,
  `id_utente` int(100) NOT NULL,
  `data_iscrizione` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `stato` enum('ammesso','in_elaborazione','non_ammesso') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `iseeu`
--

CREATE TABLE `iseeu` (
  `id_iseeu` int(100) NOT NULL,
  `id_utente` int(100) NOT NULL,
  `reddito` int(100) NOT NULL,
  `anno` year(4) NOT NULL,
  `stato` enum('calcolato','in_elaborazione') NOT NULL,
  `id_algoritmo` int(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

--
-- Trigger `iseeu`
--
DELIMITER $$
CREATE TRIGGER `prima_inserimento_anno` BEFORE INSERT ON `iseeu` FOR EACH ROW BEGIN
    IF NEW.anno IS NULL OR NEW.anno = 0 THEN
        SET NEW.anno = YEAR(CURRENT_DATE);
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Struttura della tabella `lavoratore_dipendente`
--

CREATE TABLE `lavoratore_dipendente` (
  `id_utente` int(100) NOT NULL,
  `azienda` varchar(255) DEFAULT NULL,
  `dati_INPS` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `lavoratore_indipendente`
--

CREATE TABLE `lavoratore_indipendente` (
  `id_utente` int(100) NOT NULL,
  `npartita_iva` int(11) NOT NULL,
  `tipo_attività` varchar(255) NOT NULL,
  `n_dipendenti` int(100) NOT NULL,
  `anno` int(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `lavoratore_inoccupato`
--

CREATE TABLE `lavoratore_inoccupato` (
  `id_utente` int(100) NOT NULL,
  `materia` varchar(255) NOT NULL,
  `luogo` varchar(255) NOT NULL,
  `raggio_spostamento` decimal(10,2) NOT NULL,
  `abilitazione` enum('abilitato','non abilitato','in corso') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `naspi`
--

CREATE TABLE `naspi` (
  `id_naspi` int(100) NOT NULL,
  `id_utente` int(100) NOT NULL,
  `durata` varchar(255) NOT NULL,
  `euro` decimal(10,2) NOT NULL,
  `id_algoritmo` int(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `norma`
--

CREATE TABLE `norma` (
  `id_norma` int(100) NOT NULL,
  `titolo_legge` varchar(255) NOT NULL,
  `id_algorimo` int(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `pagamento`
--

CREATE TABLE `pagamento` (
  `id_pagamento` int(100) NOT NULL,
  `id_tassa` int(100) NOT NULL,
  `lavoratore_indipendente` int(11) NOT NULL,
  `pagata` tinyint(1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `partecipazione`
--

CREATE TABLE `partecipazione` (
  `id_partecipazione` int(100) NOT NULL,
  `id_team` int(100) DEFAULT NULL,
  `dipendente` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `percorso_formazione`
--

CREATE TABLE `percorso_formazione` (
  `id_percorso` varchar(255) NOT NULL,
  `nome_percorso` varchar(255) NOT NULL,
  `durata` varchar(255) NOT NULL,
  `modalità` enum('online','offline') NOT NULL,
  `anno` int(4) NOT NULL,
  `luogo/piattaforma` varchar(255) NOT NULL,
  `titolo_richiesto` varchar(255) NOT NULL,
  `area_disciplinare` varchar(255) NOT NULL,
  `cfu_richiesti` int(10) DEFAULT NULL,
  `inizio_iscrizioni` datetime NOT NULL,
  `fine_iscrizioni` datetime NOT NULL,
  `id_algoritmo` int(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `richiesta`
--

CREATE TABLE `richiesta` (
  `id_richiesta` int(100) NOT NULL,
  `id_utente` int(100) NOT NULL,
  `id_borsa` int(100) NOT NULL,
  `data_richiesta` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `effettuazione` enum('beneficiario','non beneficiario','non idoneo','richiesta in elaborazione') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `studente`
--

CREATE TABLE `studente` (
  `id_utente` int(100) NOT NULL,
  `ultimo_titolo` varchar(255) NOT NULL,
  `ultimo_voto` int(100) NOT NULL,
  `area_disciplinare` varchar(255) NOT NULL,
  `certificazione` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `supplenza`
--

CREATE TABLE `supplenza` (
  `id_supplenza` int(100) NOT NULL,
  `id_utente` int(100) DEFAULT NULL,
  `materia` varchar(255) NOT NULL,
  `città` varchar(255) NOT NULL,
  `scuola` varchar(255) NOT NULL,
  `durata` varchar(255) NOT NULL,
  `id_algoritmo` int(100) DEFAULT NULL,
  `stato` enum('assegnata','non_assegnata','verifica_candidatura') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

--
-- Trigger `supplenza`
--
DELIMITER $$
CREATE TRIGGER `reset_supplenza_se_null` BEFORE UPDATE ON `supplenza` FOR EACH ROW BEGIN
    -- Controlla se il nuovo valore del campo è NULL 
    -- e se prima non lo era (per evitare loop inutili)
    IF NEW.id_utente IS NULL THEN
        SET NEW.stato = 'non_assegnata';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Struttura della tabella `tassa`
--

CREATE TABLE `tassa` (
  `id_tassa` int(100) NOT NULL,
  `destinatario` varchar(255) NOT NULL,
  `data_scadenza` datetime(6) NOT NULL,
  `importo` decimal(10,2) NOT NULL,
  `id_algoritmo` int(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `team`
--

CREATE TABLE `team` (
  `id_team` int(100) NOT NULL,
  `id_manager` varchar(255) DEFAULT NULL,
  `data_formazione` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

--
-- Trigger `team`
--
DELIMITER $$
CREATE TRIGGER `check_manager_role_insert` BEFORE INSERT ON `team` FOR EACH ROW BEGIN
    DECLARE ruolo_dipendente VARCHAR(100);
	IF NEW.id_manager IS NOT NULL THEN
        -- Recuperiamo il ruolo del dipendente indicato come coordinatore
        SELECT ruolo INTO ruolo_dipendente 
        FROM dipendente_officina 
        WHERE matricola = NEW.id_manager;

        -- Se il ruolo non è quello di team_manager, blocchiamo l'inserimento
        IF ruolo_dipendente != 'team_manager' THEN
            SIGNAL SQLSTATE '45000' 
            SET MESSAGE_TEXT = 'Errore: Solo un dipendente con ruolo "team_manager" può coordinare un team.';
        END IF;
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `check_manager_role_update` BEFORE UPDATE ON `team` FOR EACH ROW BEGIN
    DECLARE ruolo_dipendente VARCHAR(100);

    -- 1. Controlliamo se il campo id_manager non è nullo nel nuovo inserimento
    IF NEW.id_manager IS NOT NULL THEN
        
        -- 2. Procediamo al controllo solo se il manager è diverso da quello precedente
        -- (Evita query inutili se stiamo aggiornando altri campi come il nome del team)
        IF (OLD.id_manager IS NULL) OR (NEW.id_manager <> OLD.id_manager) THEN
            
            -- 3. Recuperiamo il ruolo dalla tabella dipendente_officina
            SELECT ruolo INTO ruolo_dipendente 
            FROM dipendente_officina 
            WHERE matricola = NEW.id_manager;

            -- 4. Verifichiamo che il ruolo sia corretto
            IF ruolo_dipendente != 'team_manager' THEN
                SIGNAL SQLSTATE '45000' 
                SET MESSAGE_TEXT = 'Errore: Il nuovo coordinatore assegnato deve avere il ruolo di "team_manager".';
            END IF;
            
        END IF;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Struttura della tabella `utente`
--

CREATE TABLE `utente` (
  `id_utente` int(100) NOT NULL,
  `cf` varchar(100) NOT NULL,
  `nome` varchar(100) NOT NULL,
  `cognome` varchar(255) NOT NULL,
  `username` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `dati_IO` varchar(255) NOT NULL,
  `sindacato` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

--
-- Indici per le tabelle scaricate
--

--
-- Indici per le tabelle `adempimento`
--
ALTER TABLE `adempimento`
  ADD PRIMARY KEY (`id_adempimento`),
  ADD KEY `adempimento_norma` (`id_norma`),
  ADD KEY `adempimento_lavoratore` (`lavoratore_indipendente`);

--
-- Indici per le tabelle `algoritmo`
--
ALTER TABLE `algoritmo`
  ADD PRIMARY KEY (`id_algoritmo`),
  ADD KEY `algoritmo_team` (`id_team`);

--
-- Indici per le tabelle `borsa_di_studio`
--
ALTER TABLE `borsa_di_studio`
  ADD PRIMARY KEY (`id_borsa`),
  ADD KEY `borsa_algoritmo` (`id_algoritmo`);

--
-- Indici per le tabelle `dipendente_officina`
--
ALTER TABLE `dipendente_officina`
  ADD PRIMARY KEY (`matricola`),
  ADD UNIQUE KEY `imei` (`imei`);

--
-- Indici per le tabelle `iscrizione`
--
ALTER TABLE `iscrizione`
  ADD PRIMARY KEY (`id_iscrizione`),
  ADD KEY `iscrizione_percorso` (`id_percorso`),
  ADD KEY `iscrizione_studente` (`id_utente`);

--
-- Indici per le tabelle `iseeu`
--
ALTER TABLE `iseeu`
  ADD PRIMARY KEY (`id_iseeu`),
  ADD UNIQUE KEY `id_utente` (`id_utente`,`anno`),
  ADD KEY `iseeu_algoritmo` (`id_algoritmo`),
  ADD KEY `iseeu_studente` (`id_utente`) USING BTREE;

--
-- Indici per le tabelle `lavoratore_dipendente`
--
ALTER TABLE `lavoratore_dipendente`
  ADD PRIMARY KEY (`id_utente`),
  ADD UNIQUE KEY `dati_INPS` (`dati_INPS`);

--
-- Indici per le tabelle `lavoratore_indipendente`
--
ALTER TABLE `lavoratore_indipendente`
  ADD PRIMARY KEY (`id_utente`),
  ADD UNIQUE KEY `npartita_iva` (`npartita_iva`);

--
-- Indici per le tabelle `lavoratore_inoccupato`
--
ALTER TABLE `lavoratore_inoccupato`
  ADD PRIMARY KEY (`id_utente`);

--
-- Indici per le tabelle `naspi`
--
ALTER TABLE `naspi`
  ADD PRIMARY KEY (`id_naspi`),
  ADD KEY `lavoratore_naspi` (`id_utente`),
  ADD KEY `naspi_algoritmo` (`id_algoritmo`);

--
-- Indici per le tabelle `norma`
--
ALTER TABLE `norma`
  ADD PRIMARY KEY (`id_norma`),
  ADD KEY `algoritmo_norma` (`id_algorimo`);

--
-- Indici per le tabelle `pagamento`
--
ALTER TABLE `pagamento`
  ADD PRIMARY KEY (`id_pagamento`),
  ADD KEY `pagamento_tassa` (`id_tassa`),
  ADD KEY `pagamento_lavoratore` (`lavoratore_indipendente`);

--
-- Indici per le tabelle `partecipazione`
--
ALTER TABLE `partecipazione`
  ADD PRIMARY KEY (`id_partecipazione`),
  ADD UNIQUE KEY `id_team` (`id_team`,`dipendente`),
  ADD KEY `dipendente_partecipa` (`dipendente`);

--
-- Indici per le tabelle `percorso_formazione`
--
ALTER TABLE `percorso_formazione`
  ADD PRIMARY KEY (`id_percorso`),
  ADD KEY `formazione_algoritmo` (`id_algoritmo`);

--
-- Indici per le tabelle `richiesta`
--
ALTER TABLE `richiesta`
  ADD PRIMARY KEY (`id_richiesta`),
  ADD UNIQUE KEY `richiesta_studente` (`id_utente`) USING BTREE,
  ADD KEY `richiesta_borsa` (`id_borsa`);

--
-- Indici per le tabelle `studente`
--
ALTER TABLE `studente`
  ADD PRIMARY KEY (`id_utente`);

--
-- Indici per le tabelle `supplenza`
--
ALTER TABLE `supplenza`
  ADD PRIMARY KEY (`id_supplenza`),
  ADD KEY `supplenza_lavoratore` (`id_utente`),
  ADD KEY `supplenza_algoritmo` (`id_algoritmo`);

--
-- Indici per le tabelle `tassa`
--
ALTER TABLE `tassa`
  ADD PRIMARY KEY (`id_tassa`),
  ADD KEY `algoritmo_tassa` (`id_algoritmo`);

--
-- Indici per le tabelle `team`
--
ALTER TABLE `team`
  ADD PRIMARY KEY (`id_team`),
  ADD UNIQUE KEY `id_manager` (`id_manager`);

--
-- Indici per le tabelle `utente`
--
ALTER TABLE `utente`
  ADD PRIMARY KEY (`id_utente`),
  ADD UNIQUE KEY `username` (`username`);

--
-- AUTO_INCREMENT per le tabelle scaricate
--

--
-- AUTO_INCREMENT per la tabella `adempimento`
--
ALTER TABLE `adempimento`
  MODIFY `id_adempimento` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `algoritmo`
--
ALTER TABLE `algoritmo`
  MODIFY `id_algoritmo` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `borsa_di_studio`
--
ALTER TABLE `borsa_di_studio`
  MODIFY `id_borsa` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `iscrizione`
--
ALTER TABLE `iscrizione`
  MODIFY `id_iscrizione` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `iseeu`
--
ALTER TABLE `iseeu`
  MODIFY `id_iseeu` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `lavoratore_dipendente`
--
ALTER TABLE `lavoratore_dipendente`
  MODIFY `id_utente` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `lavoratore_indipendente`
--
ALTER TABLE `lavoratore_indipendente`
  MODIFY `id_utente` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `lavoratore_inoccupato`
--
ALTER TABLE `lavoratore_inoccupato`
  MODIFY `id_utente` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `naspi`
--
ALTER TABLE `naspi`
  MODIFY `id_naspi` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `norma`
--
ALTER TABLE `norma`
  MODIFY `id_norma` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `pagamento`
--
ALTER TABLE `pagamento`
  MODIFY `id_pagamento` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `partecipazione`
--
ALTER TABLE `partecipazione`
  MODIFY `id_partecipazione` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `richiesta`
--
ALTER TABLE `richiesta`
  MODIFY `id_richiesta` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `studente`
--
ALTER TABLE `studente`
  MODIFY `id_utente` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `supplenza`
--
ALTER TABLE `supplenza`
  MODIFY `id_supplenza` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `tassa`
--
ALTER TABLE `tassa`
  MODIFY `id_tassa` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `team`
--
ALTER TABLE `team`
  MODIFY `id_team` int(100) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `utente`
--
ALTER TABLE `utente`
  MODIFY `id_utente` int(100) NOT NULL AUTO_INCREMENT;

--
-- Limiti per le tabelle scaricate
--

--
-- Limiti per la tabella `adempimento`
--
ALTER TABLE `adempimento`
  ADD CONSTRAINT `adempimento_lavoratore` FOREIGN KEY (`lavoratore_indipendente`) REFERENCES `lavoratore_indipendente` (`id_utente`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `adempimento_norma` FOREIGN KEY (`id_norma`) REFERENCES `norma` (`id_norma`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Limiti per la tabella `algoritmo`
--
ALTER TABLE `algoritmo`
  ADD CONSTRAINT `algoritmo_team` FOREIGN KEY (`id_team`) REFERENCES `team` (`id_team`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Limiti per la tabella `borsa_di_studio`
--
ALTER TABLE `borsa_di_studio`
  ADD CONSTRAINT `borsa_algoritmo` FOREIGN KEY (`id_algoritmo`) REFERENCES `algoritmo` (`id_algoritmo`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Limiti per la tabella `iscrizione`
--
ALTER TABLE `iscrizione`
  ADD CONSTRAINT `iscrizione_percorso` FOREIGN KEY (`id_percorso`) REFERENCES `percorso_formazione` (`id_percorso`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `iscrizione_studente` FOREIGN KEY (`id_utente`) REFERENCES `studente` (`id_utente`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Limiti per la tabella `iseeu`
--
ALTER TABLE `iseeu`
  ADD CONSTRAINT `iseeu_algoritmo` FOREIGN KEY (`id_algoritmo`) REFERENCES `algoritmo` (`id_algoritmo`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `iseeu_studente` FOREIGN KEY (`id_utente`) REFERENCES `studente` (`id_utente`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Limiti per la tabella `naspi`
--
ALTER TABLE `naspi`
  ADD CONSTRAINT `lavoratore_naspi` FOREIGN KEY (`id_utente`) REFERENCES `lavoratore_dipendente` (`id_utente`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `naspi_algoritmo` FOREIGN KEY (`id_algoritmo`) REFERENCES `algoritmo` (`id_algoritmo`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Limiti per la tabella `norma`
--
ALTER TABLE `norma`
  ADD CONSTRAINT `algoritmo_norma` FOREIGN KEY (`id_algorimo`) REFERENCES `algoritmo` (`id_algoritmo`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Limiti per la tabella `pagamento`
--
ALTER TABLE `pagamento`
  ADD CONSTRAINT `pagamento_lavoratore` FOREIGN KEY (`lavoratore_indipendente`) REFERENCES `lavoratore_indipendente` (`id_utente`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `pagamento_tassa` FOREIGN KEY (`id_tassa`) REFERENCES `tassa` (`id_tassa`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Limiti per la tabella `partecipazione`
--
ALTER TABLE `partecipazione`
  ADD CONSTRAINT `dipendente_partecipa` FOREIGN KEY (`dipendente`) REFERENCES `dipendente_officina` (`matricola`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `partecipazione_team` FOREIGN KEY (`id_team`) REFERENCES `team` (`id_team`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Limiti per la tabella `percorso_formazione`
--
ALTER TABLE `percorso_formazione`
  ADD CONSTRAINT `formazione_algoritmo` FOREIGN KEY (`id_algoritmo`) REFERENCES `algoritmo` (`id_algoritmo`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Limiti per la tabella `richiesta`
--
ALTER TABLE `richiesta`
  ADD CONSTRAINT `richiesta_borsa` FOREIGN KEY (`id_borsa`) REFERENCES `borsa_di_studio` (`id_borsa`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `richiesta_studente` FOREIGN KEY (`id_utente`) REFERENCES `studente` (`id_utente`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Limiti per la tabella `studente`
--
ALTER TABLE `studente`
  ADD CONSTRAINT `utente_studente` FOREIGN KEY (`id_utente`) REFERENCES `utente` (`id_utente`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Limiti per la tabella `supplenza`
--
ALTER TABLE `supplenza`
  ADD CONSTRAINT `supplenza_algoritmo` FOREIGN KEY (`id_algoritmo`) REFERENCES `algoritmo` (`id_algoritmo`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `supplenza_lavoratore` FOREIGN KEY (`id_utente`) REFERENCES `lavoratore_inoccupato` (`id_utente`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Limiti per la tabella `tassa`
--
ALTER TABLE `tassa`
  ADD CONSTRAINT `algoritmo_tassa` FOREIGN KEY (`id_algoritmo`) REFERENCES `algoritmo` (`id_algoritmo`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Limiti per la tabella `team`
--
ALTER TABLE `team`
  ADD CONSTRAINT `team_team_manager` FOREIGN KEY (`id_manager`) REFERENCES `dipendente_officina` (`matricola`) ON DELETE SET NULL ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
