/*
SQLyog Ultimate v12.09 (32 bit)
MySQL - 8.0.46 : Database - acme_db
*********************************************************************
*/

/*!40101 SET NAMES utf8 */;

/*!40101 SET SQL_MODE=''*/;

/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
CREATE DATABASE /*!32312 IF NOT EXISTS*/`acme_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `acme_db`;

/*Table structure for table `activity_type_master` */

DROP TABLE IF EXISTS `activity_type_master`;

CREATE TABLE `activity_type_master` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `type_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `type_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `client_type_id` bigint DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_activity_type_master_code` (`type_code`),
  KEY `idx_activity_type_client_type` (`client_type_id`),
  CONSTRAINT `fk_activity_type_client_type` FOREIGN KEY (`client_type_id`) REFERENCES `client_type` (`oid`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `activity_type_master` */

insert  into `activity_type_master`(`oid`,`type_code`,`type_name`,`client_type_id`,`is_active`) values (4,'CME','CME',1,1);

/*Table structure for table `app_dcr_worktype` */

DROP TABLE IF EXISTS `app_dcr_worktype`;

CREATE TABLE `app_dcr_worktype` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'row id',
  `emp_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT 'NULL = master row; else this employee only',
  `worktype_code` varchar(30) NOT NULL COMMENT 'backend code, e.g. WORKING, LEAVE, CLIENT, RETAILER',
  `display_name` varchar(60) NOT NULL COMMENT 'label shown to the user',
  `row_type` varchar(5) NOT NULL COMMENT 'wd = day type, attn = attendance type, av = check-in tab, tab = other tab',
  `form_open` varchar(12) NOT NULL DEFAULT 'CHECKIN' COMMENT 'WORK / ATTN for day types; CHECKIN / UNLISTED / EXPENSE / JOINT / DAYEND for tabs',
  `client_type_id` bigint DEFAULT NULL COMMENT 'check-in tab: only clients of this type',
  `sub_forms` varchar(80) NOT NULL DEFAULT '' COMMENT 'inside a check-in: ITEMS,LEAFLETS,TREATMENT',
  `sort_order` smallint NOT NULL DEFAULT '0' COMMENT 'order in the dropdown / tab strip',
  `icon` varchar(40) DEFAULT NULL COMMENT 'bootstrap-icons name shown on the tab / app tile, e.g. person-badge',
  `is_enabled` tinyint(1) NOT NULL DEFAULT '1' COMMENT '1 = shown to the user, 0 = hidden (row kept)',
  `created_by` varchar(40) DEFAULT NULL COMMENT 'who added the row (migration / admin / auto-copy)',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'when the row was added',
  `updated_by` varchar(40) DEFAULT NULL COMMENT 'last editor',
  `updated_at` datetime DEFAULT NULL COMMENT 'last edit time',
  `emp_key` varchar(40) GENERATED ALWAYS AS (coalesce(`emp_id`,_utf8mb4'')) STORED COMMENT 'emp_id or empty - makes (employee, code) unique even for master rows',
  `short_code` varchar(8) DEFAULT NULL COMMENT 'short code shown in the Attendance Report cells and legend',
  `needs_approval` tinyint(1) NOT NULL DEFAULT '1' COMMENT '1 = a submitted DCR of this work type waits for the manager approval; 0 = approved automatically on submit',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_worktype` (`emp_key`,`worktype_code`),
  KEY `ix_worktype_emp` (`emp_id`),
  KEY `fk_worktype_ctype` (`client_type_id`),
  CONSTRAINT `fk_worktype_ctype` FOREIGN KEY (`client_type_id`) REFERENCES `client_type` (`oid`)
) ENGINE=InnoDB AUTO_INCREMENT=308 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `app_dcr_worktype` */

insert  into `app_dcr_worktype`(`id`,`emp_id`,`worktype_code`,`display_name`,`row_type`,`form_open`,`client_type_id`,`sub_forms`,`sort_order`,`icon`,`is_enabled`,`created_by`,`created_at`,`updated_by`,`updated_at`,`emp_key`,`short_code`,`needs_approval`) values (1,NULL,'WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,NULL,'2026-11-09 14:24:05','ACME001','2026-11-11 17:45:26','','WO',0),(2,NULL,'ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,NULL,'2026-11-09 14:24:05',NULL,NULL,'','AT',1),(3,NULL,'LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,NULL,'2026-11-09 14:24:05',NULL,NULL,'','L',1),(4,NULL,'PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,NULL,'2026-11-09 14:24:05',NULL,NULL,'','PNR',1),(5,NULL,'R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,NULL,'2026-11-09 14:24:05',NULL,NULL,'','TRN',1),(6,NULL,'TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,NULL,'2026-11-09 14:24:05',NULL,NULL,'','TRL',1),(7,NULL,'CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,NULL,'2026-11-09 14:24:05',NULL,NULL,'','CA',1),(8,NULL,'STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,NULL,'2026-11-09 14:24:05',NULL,NULL,'','ST',1),(9,NULL,'CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,NULL,'2026-11-09 14:24:05',NULL,NULL,'','CDE',1),(10,NULL,'RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,NULL,'2026-11-09 14:24:05',NULL,NULL,'','RTM',1),(11,NULL,'CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,NULL,'2026-11-09 14:24:05',NULL,NULL,'',NULL,1),(12,NULL,'RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,NULL,'2026-11-09 14:24:05',NULL,NULL,'',NULL,1),(13,NULL,'PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,NULL,'2026-11-09 14:24:05',NULL,NULL,'',NULL,1),(14,NULL,'UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,NULL,'2026-11-09 14:24:05',NULL,NULL,'',NULL,1),(15,NULL,'JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,NULL,'2026-11-09 14:24:05',NULL,NULL,'',NULL,1),(16,NULL,'EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,NULL,'2026-11-09 14:24:05',NULL,NULL,'',NULL,1),(17,NULL,'DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,NULL,'2026-11-09 14:24:05',NULL,NULL,'',NULL,1),(18,'ACME001','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001','WO',1),(19,'ACM217','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217','WO',1),(20,'ACM216','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216','WO',1),(21,'ACM215','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215','WO',1),(22,'ACM214','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214','WO',1),(23,'ACM213','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213','WO',1),(24,'ACM212','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212','WO',1),(25,'ACM211','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211','WO',1),(26,'ACM210','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210','WO',1),(27,'ACM209','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209','WO',1),(28,'ACM218','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218','WO',1),(29,'ACM208','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208','WO',1),(30,'ACM207','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207','WO',1),(31,'ACM220','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220','WO',1),(32,'ACM219','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219','WO',1),(33,'ACM206','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206','WO',1),(34,'ACM205','WORKING','Field WORKING','wd','WORK',NULL,'',1,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205','WO',1),(35,'ACME001','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001','AT',1),(36,'ACM217','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217','AT',1),(37,'ACM216','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216','AT',1),(38,'ACM215','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215','AT',1),(39,'ACM214','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214','AT',1),(40,'ACM213','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213','AT',1),(41,'ACM212','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212','AT',1),(42,'ACM211','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211','AT',1),(43,'ACM210','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210','AT',1),(44,'ACM209','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209','AT',1),(45,'ACM218','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218','AT',1),(46,'ACM208','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208','AT',1),(47,'ACM207','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207','AT',1),(48,'ACM220','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220','AT',1),(49,'ACM219','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219','AT',1),(50,'ACM206','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206','AT',1),(51,'ACM205','ATTENDANCE','ATTENDANCE','wd','ATTN',NULL,'',2,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205','AT',1),(52,'ACME001','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001','L',1),(53,'ACM217','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217','L',1),(54,'ACM216','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216','L',1),(55,'ACM215','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215','L',1),(56,'ACM214','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214','L',1),(57,'ACM213','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213','L',1),(58,'ACM212','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212','L',1),(59,'ACM211','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211','L',1),(60,'ACM210','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210','L',1),(61,'ACM209','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209','L',1),(62,'ACM218','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218','L',1),(63,'ACM208','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208','L',1),(64,'ACM207','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207','L',1),(65,'ACM220','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220','L',1),(66,'ACM219','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219','L',1),(67,'ACM206','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206','L',1),(68,'ACM205','LEAVE','LEAVE','wd','ATTN',NULL,'',3,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205','L',1),(69,'ACME001','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001','PNR',1),(70,'ACM217','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217','PNR',1),(71,'ACM216','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216','PNR',1),(72,'ACM215','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215','PNR',1),(73,'ACM214','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214','PNR',1),(74,'ACM213','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213','PNR',1),(75,'ACM212','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212','PNR',1),(76,'ACM211','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211','PNR',1),(77,'ACM210','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210','PNR',1),(78,'ACM209','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209','PNR',1),(79,'ACM218','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218','PNR',1),(80,'ACM208','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208','PNR',1),(81,'ACM207','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207','PNR',1),(82,'ACM220','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220','PNR',1),(83,'ACM219','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219','PNR',1),(84,'ACM206','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206','PNR',1),(85,'ACM205','PNR_DAY','PNR DAY','attn','ATTN',NULL,'',4,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205','PNR',1),(86,'ACME001','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001','TRN',1),(87,'ACM217','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217','TRN',1),(88,'ACM216','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216','TRN',1),(89,'ACM215','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215','TRN',1),(90,'ACM214','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214','TRN',1),(91,'ACM213','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213','TRN',1),(92,'ACM212','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212','TRN',1),(93,'ACM211','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211','TRN',1),(94,'ACM210','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210','TRN',1),(95,'ACM209','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209','TRN',1),(96,'ACM218','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218','TRN',1),(97,'ACM208','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208','TRN',1),(98,'ACM207','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207','TRN',1),(99,'ACM220','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220','TRN',1),(100,'ACM219','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219','TRN',1),(101,'ACM206','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206','TRN',1),(102,'ACM205','R_TRAINING','R TRAINING','attn','ATTN',NULL,'',5,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205','TRN',1),(103,'ACME001','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001','TRL',1),(104,'ACM217','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217','TRL',1),(105,'ACM216','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216','TRL',1),(106,'ACM215','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215','TRL',1),(107,'ACM214','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214','TRL',1),(108,'ACM213','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213','TRL',1),(109,'ACM212','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212','TRL',1),(110,'ACM211','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211','TRL',1),(111,'ACM210','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210','TRL',1),(112,'ACM209','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209','TRL',1),(113,'ACM218','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218','TRL',1),(114,'ACM208','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208','TRL',1),(115,'ACM207','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207','TRL',1),(116,'ACM220','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220','TRL',1),(117,'ACM219','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219','TRL',1),(118,'ACM206','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206','TRL',1),(119,'ACM205','TRANSIT','Transit','attn','ATTN',NULL,'',6,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205','TRL',1),(120,'ACME001','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001','CA',1),(121,'ACM217','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217','CA',1),(122,'ACM216','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216','CA',1),(123,'ACM215','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215','CA',1),(124,'ACM214','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214','CA',1),(125,'ACM213','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213','CA',1),(126,'ACM212','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212','CA',1),(127,'ACM211','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211','CA',1),(128,'ACM210','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210','CA',1),(129,'ACM209','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209','CA',1),(130,'ACM218','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218','CA',1),(131,'ACM208','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208','CA',1),(132,'ACM207','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207','CA',1),(133,'ACM220','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220','CA',1),(134,'ACM219','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219','CA',1),(135,'ACM206','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206','CA',1),(136,'ACM205','CAMP','Camp','attn','ATTN',NULL,'',7,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205','CA',1),(137,'ACME001','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001','ST',1),(138,'ACM217','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217','ST',1),(139,'ACM216','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216','ST',1),(140,'ACM215','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215','ST',1),(141,'ACM214','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214','ST',1),(142,'ACM213','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213','ST',1),(143,'ACM212','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212','ST',1),(144,'ACM211','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211','ST',1),(145,'ACM210','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210','ST',1),(146,'ACM209','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209','ST',1),(147,'ACM218','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218','ST',1),(148,'ACM208','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208','ST',1),(149,'ACM207','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207','ST',1),(150,'ACM220','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220','ST',1),(151,'ACM219','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219','ST',1),(152,'ACM206','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206','ST',1),(153,'ACM205','STUDY','STUDY','attn','ATTN',NULL,'',8,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205','ST',1),(154,'ACME001','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001','CDE',1),(155,'ACM217','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217','CDE',1),(156,'ACM216','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216','CDE',1),(157,'ACM215','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215','CDE',1),(158,'ACM214','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214','CDE',1),(159,'ACM213','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213','CDE',1),(160,'ACM212','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212','CDE',1),(161,'ACM211','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211','CDE',1),(162,'ACM210','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210','CDE',1),(163,'ACM209','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209','CDE',1),(164,'ACM218','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218','CDE',1),(165,'ACM208','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208','CDE',1),(166,'ACM207','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207','CDE',1),(167,'ACM220','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220','CDE',1),(168,'ACM219','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219','CDE',1),(169,'ACM206','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206','CDE',1),(170,'ACM205','CDE','CDE','attn','ATTN',NULL,'',9,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205','CDE',1),(171,'ACME001','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001','RTM',1),(172,'ACM217','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217','RTM',1),(173,'ACM216','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216','RTM',1),(174,'ACM215','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215','RTM',1),(175,'ACM214','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214','RTM',1),(176,'ACM213','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213','RTM',1),(177,'ACM212','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212','RTM',1),(178,'ACM211','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211','RTM',1),(179,'ACM210','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210','RTM',1),(180,'ACM209','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209','RTM',1),(181,'ACM218','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218','RTM',1),(182,'ACM208','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208','RTM',1),(183,'ACM207','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207','RTM',1),(184,'ACM220','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220','RTM',1),(185,'ACM219','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219','RTM',1),(186,'ACM206','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206','RTM',1),(187,'ACM205','RTM','RTM','attn','ATTN',NULL,'',10,NULL,1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205','RTM',1),(188,'ACME001','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001',NULL,1),(189,'ACM217','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217',NULL,1),(190,'ACM216','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216',NULL,1),(191,'ACM215','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215',NULL,1),(192,'ACM214','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214',NULL,1),(193,'ACM213','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213',NULL,1),(194,'ACM212','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212',NULL,1),(195,'ACM211','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211',NULL,1),(196,'ACM210','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210',NULL,1),(197,'ACM209','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209',NULL,1),(198,'ACM218','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218',NULL,1),(199,'ACM208','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208',NULL,1),(200,'ACM207','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207',NULL,1),(201,'ACM220','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220',NULL,1),(202,'ACM219','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219',NULL,1),(203,'ACM206','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206',NULL,1),(204,'ACM205','CLIENT','Doctor Checkin','av','CHECKIN',NULL,'ITEMS,LEAFLETS,TREATMENT',10,'person-badge',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205',NULL,1),(205,'ACME001','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001',NULL,1),(206,'ACM217','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217',NULL,1),(207,'ACM216','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216',NULL,1),(208,'ACM215','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215',NULL,1),(209,'ACM214','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214',NULL,1),(210,'ACM213','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213',NULL,1),(211,'ACM212','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212',NULL,1),(212,'ACM211','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211',NULL,1),(213,'ACM210','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210',NULL,1),(214,'ACM209','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209',NULL,1),(215,'ACM218','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218',NULL,1),(216,'ACM208','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208',NULL,1),(217,'ACM207','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207',NULL,1),(218,'ACM220','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220',NULL,1),(219,'ACM219','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219',NULL,1),(220,'ACM206','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206',NULL,1),(221,'ACM205','RETAILER','Chemist Check In','av','CHECKIN',NULL,'ITEMS',20,'shop',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205',NULL,1),(222,'ACME001','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001',NULL,1),(223,'ACM217','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217',NULL,1),(224,'ACM216','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216',NULL,1),(225,'ACM215','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215',NULL,1),(226,'ACM214','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214',NULL,1),(227,'ACM213','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213',NULL,1),(228,'ACM212','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212',NULL,1),(229,'ACM211','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211',NULL,1),(230,'ACM210','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210',NULL,1),(231,'ACM209','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209',NULL,1),(232,'ACM218','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218',NULL,1),(233,'ACM208','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208',NULL,1),(234,'ACM207','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207',NULL,1),(235,'ACM220','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220',NULL,1),(236,'ACM219','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219',NULL,1),(237,'ACM206','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206',NULL,1),(238,'ACM205','PARTY','Stockist Check in','av','CHECKIN',NULL,'ITEMS',30,'truck',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205',NULL,1),(239,'ACME001','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001',NULL,1),(240,'ACM217','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217',NULL,1),(241,'ACM216','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216',NULL,1),(242,'ACM215','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215',NULL,1),(243,'ACM214','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214',NULL,1),(244,'ACM213','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213',NULL,1),(245,'ACM212','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212',NULL,1),(246,'ACM211','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211',NULL,1),(247,'ACM210','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210',NULL,1),(248,'ACM209','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209',NULL,1),(249,'ACM218','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218',NULL,1),(250,'ACM208','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208',NULL,1),(251,'ACM207','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207',NULL,1),(252,'ACM220','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220',NULL,1),(253,'ACM219','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219',NULL,1),(254,'ACM206','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206',NULL,1),(255,'ACM205','UNLISTED','Unlisted Check-in','tab','UNLISTED',NULL,'ITEMS,LEAFLETS',40,'person-plus',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205',NULL,1),(256,'ACME001','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001',NULL,1),(257,'ACM217','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217',NULL,1),(258,'ACM216','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216',NULL,1),(259,'ACM215','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215',NULL,1),(260,'ACM214','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214',NULL,1),(261,'ACM213','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213',NULL,1),(262,'ACM212','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212',NULL,1),(263,'ACM211','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211',NULL,1),(264,'ACM210','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210',NULL,1),(265,'ACM209','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209',NULL,1),(266,'ACM218','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218',NULL,1),(267,'ACM208','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208',NULL,1),(268,'ACM207','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207',NULL,1),(269,'ACM220','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220',NULL,1),(270,'ACM219','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219',NULL,1),(271,'ACM206','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206',NULL,1),(272,'ACM205','JOINT','Joint Working','tab','JOINT',NULL,'',50,'people',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205',NULL,1),(273,'ACME001','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001',NULL,1),(274,'ACM217','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217',NULL,1),(275,'ACM216','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216',NULL,1),(276,'ACM215','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215',NULL,1),(277,'ACM214','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214',NULL,1),(278,'ACM213','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213',NULL,1),(279,'ACM212','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212',NULL,1),(280,'ACM211','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211',NULL,1),(281,'ACM210','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210',NULL,1),(282,'ACM209','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209',NULL,1),(283,'ACM218','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218',NULL,1),(284,'ACM208','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208',NULL,1),(285,'ACM207','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207',NULL,1),(286,'ACM220','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220',NULL,1),(287,'ACM219','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219',NULL,1),(288,'ACM206','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206',NULL,1),(289,'ACM205','EXPENSE','Daily Expense','tab','EXPENSE',NULL,'',60,'wallet2',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205',NULL,1),(290,'ACME001','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACME001',NULL,1),(291,'ACM217','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM217',NULL,1),(292,'ACM216','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM216',NULL,1),(293,'ACM215','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM215',NULL,1),(294,'ACM214','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM214',NULL,1),(295,'ACM213','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM213',NULL,1),(296,'ACM212','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM212',NULL,1),(297,'ACM211','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM211',NULL,1),(298,'ACM210','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM210',NULL,1),(299,'ACM209','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM209',NULL,1),(300,'ACM218','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM218',NULL,1),(301,'ACM208','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM208',NULL,1),(302,'ACM207','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM207',NULL,1),(303,'ACM220','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM220',NULL,1),(304,'ACM219','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM219',NULL,1),(305,'ACM206','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM206',NULL,1),(306,'ACM205','DAYEND','Day End','tab','DAYEND',NULL,'',70,'moon',1,'migration','2026-11-09 14:24:05',NULL,NULL,'ACM205',NULL,1);

/*Table structure for table `app_validations` */

DROP TABLE IF EXISTS `app_validations`;

CREATE TABLE `app_validations` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'NULL = Default Configuration, Value = Employee Specific',
  `config_code` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `display_name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `module_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `screen_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT '',
  `platform` enum('WEB','APP','BOTH') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'BOTH',
  `config_type` enum('VALIDATION','VISIBILITY','FEATURE','SETTING','LIMIT','PERMISSION') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `data_type` enum('BOOLEAN','INTEGER','DECIMAL','STRING','TIME','DATE','JSON') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `config_value` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `default_value` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_enabled` tinyint(1) DEFAULT '1',
  `is_active` tinyint(1) DEFAULT '1',
  `display_order` int DEFAULT '0',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `emp_key` varchar(100) COLLATE utf8mb4_unicode_ci GENERATED ALWAYS AS (coalesce(`emp_id`,_utf8mb4'')) STORED COMMENT 'emp_id or empty - makes (employee, code) unique even for master rows',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_emp_config` (`emp_id`,`config_code`),
  UNIQUE KEY `uk_emp_key_code` (`emp_key`,`config_code`),
  KEY `idx_module` (`module_name`),
  KEY `idx_platform` (`platform`),
  KEY `idx_type` (`config_type`)
) ENGINE=InnoDB AUTO_INCREMENT=668 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `app_validations` */

insert  into `app_validations`(`id`,`emp_id`,`config_code`,`display_name`,`module_name`,`screen_name`,`platform`,`config_type`,`data_type`,`config_value`,`default_value`,`description`,`is_enabled`,`is_active`,`display_order`,`created_at`,`updated_at`,`emp_key`) values (1,NULL,'TP_VALIDATION','TP Validation','TP','','APP','VALIDATION','INTEGER','33',NULL,'TP reminder and lock day',1,1,1,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(2,NULL,'DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-08-04 12:36:15','2026-11-10 13:03:15',''),(3,NULL,'STOCK_VALIDATION','Stock Validation','STOCK','','APP','VALIDATION','INTEGER','7',NULL,'Stock validation days',1,1,3,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(4,NULL,'EXPENSE_VALIDATION','Expense Validation','EXPENSE','','APP','VALIDATION','INTEGER','5',NULL,'Expense submission lock day',1,1,4,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(5,NULL,'GEO_FENCING_DISTANCE','Geo Fencing Distance','GPS','','APP','SETTING','INTEGER','300',NULL,'Geo fencing distance in meters',1,1,5,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(6,NULL,'E_DETAILING','eDetailing','VISUAL_ADS','','APP','FEATURE','BOOLEAN','true',NULL,'Enable eDetailing',1,1,6,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(7,NULL,'CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','FALSE',NULL,'Client check-in/check-out validation',1,1,7,'2026-08-04 12:36:15','2026-11-10 13:03:16',''),(8,NULL,'TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Check TP before DCR submission',1,1,8,'2026-08-04 12:36:15','2026-11-10 13:03:13',''),(9,NULL,'VOICE_RECORDING','Voice Recording','ADD_VISIT','','APP','VISIBILITY','BOOLEAN','true',NULL,'Show voice recording',1,1,9,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(10,NULL,'LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Previous DCR validation',1,1,10,'2026-08-04 12:36:15','2026-11-10 13:03:17',''),(11,NULL,'DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'DCR remarks mandatory',1,1,11,'2026-08-04 12:36:15','2026-11-10 13:03:17',''),(12,NULL,'ADD_GIFT','Add Gift','ADD_VISIT','','APP','VISIBILITY','BOOLEAN','true',NULL,'Show Add Gift button',1,1,12,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(13,NULL,'ADD_SAMPLE','Add Sample','ADD_VISIT','','APP','VISIBILITY','BOOLEAN','true',NULL,'Show Add Sample button',1,1,13,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(14,NULL,'SIGNATURE','Signature','ADD_VISIT','','APP','VISIBILITY','BOOLEAN','true',NULL,'Show signature option',1,1,14,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(15,NULL,'RATING_REMARKS','Rating Remarks','ADD_VISIT','','APP','VISIBILITY','BOOLEAN','true',NULL,'Show rating remarks',1,1,15,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(16,NULL,'UPDATE_LOCATION','Update Location','GPS','','APP','VISIBILITY','BOOLEAN','true',NULL,'Show update location',1,1,16,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(17,NULL,'QUIZ','Quiz','QUIZ','','APP','FEATURE','BOOLEAN','true',NULL,'Enable quiz',1,1,17,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(18,NULL,'GET_LOCATION_INTERVAL','Get Location Interval','GPS','','APP','SETTING','INTEGER','10',NULL,'Location update interval in minutes',1,1,18,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(19,NULL,'CHANGE_PASSWORD_DASHBOARD','Change Password Dashboard','SECURITY','','WEB','FEATURE','BOOLEAN','true',NULL,'Force password change',1,1,19,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(20,NULL,'BROADCASTING','Broadcasting','NOTIFICATION','','WEB','FEATURE','BOOLEAN','true',NULL,'Enable broadcasting',1,1,20,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(21,NULL,'DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','TRUE',NULL,'DCR approval required',1,1,21,'2026-08-04 12:36:15','2026-11-10 13:03:17',''),(22,NULL,'STOCK_EDIT_DAYS','Stock Edit Days','STOCK','','WEB','SETTING','INTEGER','1',NULL,'Allowed stock edit days',1,1,22,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(23,NULL,'DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(24,NULL,'DAY_START','Day Start','DAY_START','','APP','VALIDATION','BOOLEAN','true',NULL,'Enable day start',1,1,24,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(25,NULL,'CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(26,NULL,'UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(27,NULL,'UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(28,NULL,'UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(29,NULL,'UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(30,NULL,'MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(31,NULL,'EMPLOYEE_GPS_ON_OFF_CHECK','Employee GPS Check','GPS','','APP','VALIDATION','BOOLEAN','true',NULL,'GPS should be ON',1,1,31,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(32,NULL,'DAY_START_TIME','Day Start Time','DAY_START','','APP','SETTING','TIME','10:00',NULL,'Allowed day start time',1,1,32,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(33,NULL,'DAY_PLANNER_VISIBILITY','Day Planner Visibility','WORK','','APP','VISIBILITY','BOOLEAN','true',NULL,'Show Day Planner',1,1,33,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(34,NULL,'DAY_PLANNER_VALIDATION','Day Planner Validation','WORK','','APP','VALIDATION','BOOLEAN','true',NULL,'Day Planner mandatory',1,1,34,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(35,NULL,'GEO_FENCING_ALLOW','Geo Fencing Allow','GPS','','APP','VALIDATION','BOOLEAN','true',NULL,'Enable Geo Fencing',1,1,35,'2026-08-04 12:36:15','2026-08-04 12:36:15',''),(36,NULL,'DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12',''),(37,NULL,'DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12',''),(38,NULL,'DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12',''),(39,NULL,'METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12',''),(40,NULL,'DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-20:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 18:02:55',''),(41,NULL,'DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12',''),(42,NULL,'UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12',''),(43,NULL,'UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12',''),(44,NULL,'UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12',''),(45,NULL,'UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12',''),(53,'ACME001','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACME001'),(54,'ACM217','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACM217'),(55,'ACM216','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACM216'),(56,'ACM215','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACM215'),(57,'ACM214','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACM214'),(58,'ACM213','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACM213'),(59,'ACM212','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACM212'),(60,'ACM211','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACM211'),(61,'ACM210','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACM210'),(62,'ACM209','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACM209'),(63,'ACM218','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACM218'),(64,'ACM208','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACM208'),(65,'ACM207','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACM207'),(66,'ACM220','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACM220'),(67,'ACM219','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACM219'),(68,'ACM206','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACM206'),(69,'ACM205','DCR_VALIDATION','DCR Validation','DCR','','APP','VALIDATION','BOOLEAN','TRUE',NULL,'Enable DCR validation',1,1,2,'2026-11-09 14:24:12','2026-11-10 13:03:24','ACM205'),(70,'ACME001','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(71,'ACM217','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(72,'ACM216','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(73,'ACM215','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(74,'ACM214','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(75,'ACM213','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(76,'ACM212','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(77,'ACM211','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(78,'ACM210','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(79,'ACM209','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(80,'ACM218','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(81,'ACM208','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(82,'ACM207','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(83,'ACM220','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(84,'ACM219','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(85,'ACM206','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(86,'ACM205','CLIENT_IN_OUT','Client In Out','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Client check-in/check-out validation',1,1,7,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(87,'ACME001','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(88,'ACM217','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(89,'ACM216','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(90,'ACM215','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(91,'ACM214','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(92,'ACM213','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(93,'ACM212','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(94,'ACM211','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(95,'ACM210','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(96,'ACM209','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(97,'ACM218','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(98,'ACM208','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(99,'ACM207','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(100,'ACM220','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(101,'ACM219','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(102,'ACM206','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(103,'ACM205','TP_SUBMIT_CHECK','TP Submit Check','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Check TP before DCR submission',1,1,8,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(104,'ACME001','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(105,'ACM217','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(106,'ACM216','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(107,'ACM215','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(108,'ACM214','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(109,'ACM213','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(110,'ACM212','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(111,'ACM211','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(112,'ACM210','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(113,'ACM209','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(114,'ACM218','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(115,'ACM208','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(116,'ACM207','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(117,'ACM220','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(118,'ACM219','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(119,'ACM206','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(120,'ACM205','LAST_DATE_DCR_CHECKING','Last Date DCR Checking','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Previous DCR validation',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(121,'ACME001','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(122,'ACM217','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(123,'ACM216','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(124,'ACM215','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(125,'ACM214','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(126,'ACM213','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(127,'ACM212','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(128,'ACM211','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(129,'ACM210','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(130,'ACM209','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(131,'ACM218','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(132,'ACM208','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(133,'ACM207','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(134,'ACM220','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(135,'ACM219','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(136,'ACM206','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(137,'ACM205','DCR_REMARKS','DCR Remarks','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'DCR remarks mandatory',1,1,11,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(138,'ACME001','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(139,'ACM217','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(140,'ACM216','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(141,'ACM215','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(142,'ACM214','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(143,'ACM213','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(144,'ACM212','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(145,'ACM211','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(146,'ACM210','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(147,'ACM209','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(148,'ACM218','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(149,'ACM208','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(150,'ACM207','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(151,'ACM220','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(152,'ACM219','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(153,'ACM206','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(154,'ACM205','DCR_APPROVAL','DCR Approval','DCR','','WEB','FEATURE','BOOLEAN','true',NULL,'DCR approval required',1,1,21,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(155,'ACME001','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(156,'ACM217','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(157,'ACM216','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(158,'ACM215','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(159,'ACM214','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(160,'ACM213','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(161,'ACM212','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(162,'ACM211','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(163,'ACM210','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(164,'ACM209','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(165,'ACM218','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(166,'ACM208','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(167,'ACM207','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(168,'ACM220','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(169,'ACM219','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(170,'ACM206','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(171,'ACM205','DCR_EDIT_DAYS','DCR Edit Days','DCR','','WEB','SETTING','INTEGER','1',NULL,'Allowed DCR edit days',1,1,23,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(172,'ACME001','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(173,'ACM217','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(174,'ACM216','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(175,'ACM215','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(176,'ACM214','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(177,'ACM213','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(178,'ACM212','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(179,'ACM211','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(180,'ACM210','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(181,'ACM209','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(182,'ACM218','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(183,'ACM208','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(184,'ACM207','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(185,'ACM220','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(186,'ACM219','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(187,'ACM206','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(188,'ACM205','CHECKOUT','Checkout','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Checkout remarks mandatory',1,1,25,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(189,'ACME001','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(190,'ACM217','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(191,'ACM216','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(192,'ACM215','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(193,'ACM214','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(194,'ACM213','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(195,'ACM212','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(196,'ACM211','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(197,'ACM210','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(198,'ACM209','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(199,'ACM218','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(200,'ACM208','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(201,'ACM207','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(202,'ACM220','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(203,'ACM219','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(204,'ACM206','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(205,'ACM205','UNLISTED_VISIT_MOBILE','Unlisted Visit Mobile','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Mobile mandatory',1,1,26,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(206,'ACME001','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(207,'ACM217','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(208,'ACM216','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(209,'ACM215','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(210,'ACM214','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(211,'ACM213','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(212,'ACM212','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(213,'ACM211','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(214,'ACM210','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(215,'ACM209','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(216,'ACM218','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(217,'ACM208','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(218,'ACM207','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(219,'ACM220','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(220,'ACM219','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(221,'ACM206','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(222,'ACM205','UNLISTED_VISIT_EMAIL','Unlisted Visit Email','DCR','','APP','VALIDATION','BOOLEAN','false',NULL,'Email mandatory',1,1,27,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(223,'ACME001','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(224,'ACM217','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(225,'ACM216','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(226,'ACM215','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(227,'ACM214','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(228,'ACM213','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(229,'ACM212','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(230,'ACM211','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(231,'ACM210','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(232,'ACM209','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(233,'ACM218','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(234,'ACM208','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(235,'ACM207','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(236,'ACM220','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(237,'ACM219','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(238,'ACM206','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(239,'ACM205','UNLISTED_VISIT_CATEGORY','Unlisted Visit Category','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Category mandatory',1,1,28,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(240,'ACME001','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(241,'ACM217','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(242,'ACM216','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(243,'ACM215','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(244,'ACM214','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(245,'ACM213','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(246,'ACM212','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(247,'ACM211','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(248,'ACM210','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(249,'ACM209','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(250,'ACM218','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(251,'ACM208','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(252,'ACM207','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(253,'ACM220','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(254,'ACM219','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(255,'ACM206','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(256,'ACM205','UNLISTED_VISIT_SPECIALITY','Unlisted Visit Speciality','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Speciality mandatory',1,1,29,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(257,'ACME001','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(258,'ACM217','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(259,'ACM216','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(260,'ACM215','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(261,'ACM214','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(262,'ACM213','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(263,'ACM212','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(264,'ACM211','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(265,'ACM210','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(266,'ACM209','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(267,'ACM218','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(268,'ACM208','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(269,'ACM207','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(270,'ACM220','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(271,'ACM219','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(272,'ACM206','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(273,'ACM205','MEETING_CHECK_IN_MOBILE','Meeting Check-in Mobile','DCR','','APP','VALIDATION','BOOLEAN','true',NULL,'Meeting mobile mandatory',1,1,30,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(274,'ACME001','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(275,'ACM217','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(276,'ACM216','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(277,'ACM215','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(278,'ACM214','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(279,'ACM213','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(280,'ACM212','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(281,'ACM211','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(282,'ACM210','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(283,'ACM209','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(284,'ACM218','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(285,'ACM208','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(286,'ACM207','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(287,'ACM220','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(288,'ACM219','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(289,'ACM206','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(290,'ACM205','DAY_START_STOP_BEFORE_TIME','Earliest time to start the day','DCR','START_DAY','APP','LIMIT','TIME','08:00','08:00','A day cannot be started before this time (today only).',1,1,10,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(291,'ACME001','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(292,'ACM217','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(293,'ACM216','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(294,'ACM215','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(295,'ACM214','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(296,'ACM213','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(297,'ACM212','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(298,'ACM211','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(299,'ACM210','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(300,'ACM209','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(301,'ACM218','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(302,'ACM208','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(303,'ACM207','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(304,'ACM220','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(305,'ACM219','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(306,'ACM206','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(307,'ACM205','DAY_START_TRAVEL_MODE_VISIBLITY','Show travel mode at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the travel mode field.',1,1,12,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(308,'ACME001','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(309,'ACM217','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(310,'ACM216','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(311,'ACM215','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(312,'ACM214','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(313,'ACM213','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(314,'ACM212','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(315,'ACM211','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(316,'ACM210','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(317,'ACM209','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(318,'ACM218','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(319,'ACM208','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(320,'ACM207','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(321,'ACM220','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(322,'ACM219','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(323,'ACM206','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(324,'ACM205','DAY_START_TRAVEL_MODE_MANDATORY','Travel mode is mandatory','DCR','START_DAY','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = a field day cannot start without a travel mode.',1,1,13,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(325,'ACME001','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(326,'ACM217','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(327,'ACM216','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(328,'ACM215','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(329,'ACM214','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(330,'ACM213','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(331,'ACM212','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(332,'ACM211','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(333,'ACM210','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(334,'ACM209','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(335,'ACM218','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(336,'ACM208','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(337,'ACM207','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(338,'ACM220','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(339,'ACM219','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(340,'ACM206','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(341,'ACM205','METER_READING_DAYSTART_VISIBLITY','Show meter reading at Start Day','DCR','START_DAY','APP','VISIBILITY','BOOLEAN','FALSE','FALSE','TRUE shows the meter start field.',1,1,14,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(342,'ACME001','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-18:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(343,'ACM217','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-18:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(344,'ACM216','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-18:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(345,'ACM215','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-18:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(346,'ACM214','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-18:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(347,'ACM213','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-18:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(348,'ACM212','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-18:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(349,'ACM211','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-18:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(350,'ACM210','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-18:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(351,'ACM209','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-18:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(352,'ACM218','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-18:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(353,'ACM208','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-18:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(354,'ACM207','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-18:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(355,'ACM220','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-18:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(356,'ACM219','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-18:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(357,'ACM206','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-18:00','08:00-18:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(358,'ACM205','DCR_BETWEEN_TIME','Client calls allowed between','DCR','CHECKIN','APP','LIMIT','STRING','08:00-20:00','08:00-20:00','Check-in / check-out time of a call must fall in this window (HH:mm-HH:mm).',1,1,20,'2026-11-09 14:24:12','2026-11-09 18:05:00','ACM205'),(359,'ACME001','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(360,'ACM217','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(361,'ACM216','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(362,'ACM215','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(363,'ACM214','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(364,'ACM213','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(365,'ACM212','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(366,'ACM211','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(367,'ACM210','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(368,'ACM209','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(369,'ACM218','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(370,'ACM208','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(371,'ACM207','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(372,'ACM220','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(373,'ACM219','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(374,'ACM206','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(375,'ACM205','DAYEND_BEFORE_DAYSTART_VALIDATION','Day end cannot be before day start','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = a past day cannot be submitted with a time out earlier than its time in.',1,1,31,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(376,'ACME001','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(377,'ACM217','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(378,'ACM216','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(379,'ACM215','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(380,'ACM214','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(381,'ACM213','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(382,'ACM212','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(383,'ACM211','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(384,'ACM210','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(385,'ACM209','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(386,'ACM218','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(387,'ACM208','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(388,'ACM207','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(389,'ACM220','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(390,'ACM219','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(391,'ACM206','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(392,'ACM205','UNLISTED_CLIENT_MAXIMUM_VALIDATION','Max unlisted check-ins per day','DCR','UNLISTED','APP','LIMIT','INTEGER','0','0','0 = no limit.',1,1,40,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(393,'ACME001','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(394,'ACM217','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(395,'ACM216','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(396,'ACM215','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(397,'ACM214','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(398,'ACM213','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(399,'ACM212','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(400,'ACM211','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(401,'ACM210','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(402,'ACM209','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(403,'ACM218','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(404,'ACM208','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(405,'ACM207','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(406,'ACM220','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(407,'ACM219','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(408,'ACM206','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(409,'ACM205','UNLISTED_VISIT_CATEGORY_VISIBLITY','Unlisted: show category','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,45,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(410,'ACME001','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(411,'ACM217','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(412,'ACM216','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(413,'ACM215','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(414,'ACM214','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(415,'ACM213','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(416,'ACM212','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(417,'ACM211','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(418,'ACM210','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(419,'ACM209','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(420,'ACM218','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(421,'ACM208','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(422,'ACM207','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(423,'ACM220','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(424,'ACM219','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(425,'ACM206','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(426,'ACM205','UNLISTED_VISIT_SPECIALITY_VISIBLITY','Unlisted: show speciality','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,46,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(427,'ACME001','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACME001'),(428,'ACM217','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM217'),(429,'ACM216','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM216'),(430,'ACM215','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM215'),(431,'ACM214','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM214'),(432,'ACM213','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM213'),(433,'ACM212','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM212'),(434,'ACM211','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM211'),(435,'ACM210','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM210'),(436,'ACM209','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM209'),(437,'ACM218','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM218'),(438,'ACM208','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM208'),(439,'ACM207','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM207'),(440,'ACM220','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM220'),(441,'ACM219','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM219'),(442,'ACM206','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM206'),(443,'ACM205','UNLISTED_VISIT_MOBILE_VISIBLITY','Unlisted: show mobile','DCR','UNLISTED','APP','VISIBILITY','BOOLEAN','TRUE','TRUE','FALSE hides the field; the mandatory rule works only while this is TRUE.',1,1,47,'2026-11-09 14:24:12','2026-11-09 14:24:12','ACM205'),(564,NULL,'TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16',''),(565,'ACM205','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACM205'),(566,'ACM206','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACM206'),(567,'ACM219','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACM219'),(568,'ACM220','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACM220'),(569,'ACM207','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACM207'),(570,'ACM208','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACM208'),(571,'ACM218','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACM218'),(572,'ACM209','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACM209'),(573,'ACM210','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACM210'),(574,'ACM211','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACM211'),(575,'ACM212','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACM212'),(576,'ACM213','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACM213'),(577,'ACM214','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACM214'),(578,'ACM215','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACM215'),(579,'ACM216','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACM216'),(580,'ACM217','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACM217'),(581,'ACME001','TP_VALIDATE_FILTER','DCR follows the approved tour plan','DCR','START_DAY','APP','VALIDATION','BOOLEAN','FALSE','FALSE','TRUE = the day can start only from an area of the approved tour plan of that date, and check-in lists only the planned clients (an area with no client picked offers all its clients).',1,1,15,'2026-11-09 20:16:16','2026-11-09 20:16:16','ACME001'),(582,NULL,'DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14',''),(585,'ACM205','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACM205'),(586,'ACM206','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACM206'),(587,'ACM219','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACM219'),(588,'ACM220','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACM220'),(589,'ACM207','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACM207'),(590,'ACM208','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACM208'),(591,'ACM218','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACM218'),(592,'ACM209','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACM209'),(593,'ACM210','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACM210'),(594,'ACM211','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACM211'),(595,'ACM212','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACM212'),(596,'ACM213','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACM213'),(597,'ACM214','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACM214'),(598,'ACM215','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACM215'),(599,'ACM216','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACM216'),(600,'ACM217','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACM217'),(601,'ACME001','DAY_END_TIME','Latest time to end / submit the day','DCR','DAY_END','APP','LIMIT','TIME','23:59','23:59','The day cannot be ended / submitted after this time (today only). Past days are not affected.',1,1,15,'2026-11-11 11:35:14','2026-11-11 11:35:14','ACME001'),(618,NULL,'DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07',''),(619,'ACM205','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACM205'),(620,'ACM206','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACM206'),(621,'ACM219','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACM219'),(622,'ACM220','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACM220'),(623,'ACM207','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACM207'),(624,'ACM208','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACM208'),(625,'ACM218','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACM218'),(626,'ACM209','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACM209'),(627,'ACM210','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACM210'),(628,'ACM211','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACM211'),(629,'ACM212','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACM212'),(630,'ACM213','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACM213'),(631,'ACM214','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACM214'),(632,'ACM215','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACM215'),(633,'ACM216','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACM216'),(634,'ACM217','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACM217'),(635,'ACME001','DCR_APPROVAL_REQUIRED','DCR approval system','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the company works with DCR approval: the work types marked \"needs approval\" wait for the manager, and a DCR that is not approved shows as Absent in the Attendance Report. FALSE = no approval at all: every submitted DCR is approved automatically and nothing is Absent for want of approval.',1,1,18,'2026-11-11 17:38:07','2026-11-11 17:38:07','ACME001'),(650,NULL,'FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43',''),(651,'ACM205','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACM205'),(652,'ACM206','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACM206'),(653,'ACM219','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACM219'),(654,'ACM220','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACM220'),(655,'ACM207','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACM207'),(656,'ACM208','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACM208'),(657,'ACM218','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACM218'),(658,'ACM209','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACM209'),(659,'ACM210','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACM210'),(660,'ACM211','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACM211'),(661,'ACM212','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACM212'),(662,'ACM213','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACM213'),(663,'ACM214','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACM214'),(664,'ACM215','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACM215'),(665,'ACM216','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACM216'),(666,'ACM217','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACM217'),(667,'ACME001','FINAL_SUBMIT_REQUIRED','Final submit required','DCR','SUBMIT','APP','VALIDATION','BOOLEAN','TRUE','TRUE','TRUE = the DCR counts only after the Final Submit (a draft is Absent). FALSE = Final Submit is not needed: Day End is the final submit, and a started DCR counts in the Attendance Report even if it stays a draft.',1,1,19,'2026-11-11 18:17:43','2026-11-11 18:17:43','ACME001');

/*Table structure for table `area_master` */

DROP TABLE IF EXISTS `area_master`;

CREATE TABLE `area_master` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `area_code` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `area_name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `city` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `state_oid` bigint DEFAULT NULL,
  `hq_oid` bigint DEFAULT NULL,
  `emp_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '-> emp_detail.emp_id (whose area)',
  `pincode` varchar(12) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `google_place_name` varchar(300) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'full place name picked from Google, e.g. Adajan, Surat, Gujarat, India (area_name = its first comma part)',
  `google_place_id` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Google place id of the picked place',
  `latitude` decimal(10,7) DEFAULT NULL COMMENT 'latitude of the place (Google)',
  `longitude` decimal(10,7) DEFAULT NULL COMMENT 'longitude of the place (Google)',
  `area_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `distance_km` decimal(8,2) DEFAULT NULL,
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Y',
  `approval_status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'APPROVED' COMMENT 'PENDING_MANAGER / PENDING_ADMIN / APPROVED / REJECTED',
  `add_requested_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `manager_approved_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `manager_approved_on` datetime DEFAULT NULL,
  `approved_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `approved_on` datetime DEFAULT NULL,
  `rejected_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `rejected_on` datetime DEFAULT NULL,
  `reject_reason` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_delete_requested` tinyint(1) NOT NULL DEFAULT '0',
  `delete_status` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'PENDING_MANAGER / PENDING_ADMIN / APPROVED / REJECTED',
  `delete_requested_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `delete_request_reason` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_area_code` (`area_code`),
  KEY `ix_area_status` (`status`),
  KEY `ix_area_hq` (`hq_oid`),
  KEY `ix_area_emp` (`emp_id`),
  KEY `ix_area_approval` (`approval_status`),
  CONSTRAINT `fk_area_emp` FOREIGN KEY (`emp_id`) REFERENCES `emp_detail` (`emp_id`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `area_master` */

insert  into `area_master`(`oid`,`area_code`,`area_name`,`city`,`state_oid`,`hq_oid`,`emp_id`,`pincode`,`google_place_name`,`google_place_id`,`latitude`,`longitude`,`area_type`,`distance_km`,`status`,`approval_status`,`add_requested_by`,`manager_approved_by`,`manager_approved_on`,`approved_by`,`approved_on`,`rejected_by`,`rejected_on`,`reject_reason`,`is_delete_requested`,`delete_status`,`delete_requested_by`,`delete_request_reason`,`created_by`,`created_on`,`updated_by`,`updated_on`) values (1,'AR-NAV','Navrangpura','Ahmedabad',1,1,NULL,'380009',NULL,NULL,NULL,NULL,'Core','3.00','Y','APPROVED',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,'2026-07-18 20:41:43',NULL,'2026-07-18 20:41:43'),(2,'AR-SAT','Satellite','Ahmedabad',1,1,NULL,'380015',NULL,NULL,NULL,NULL,'Core','5.50','Y','APPROVED',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,'2026-07-18 20:41:43',NULL,'2026-07-18 20:41:43'),(3,'AR-ADAJ','Adajan','Surat',1,2,NULL,'395009',NULL,NULL,NULL,NULL,'Core','4.00','Y','APPROVED',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,'2026-07-18 20:41:43',NULL,'2026-07-18 20:41:43'),(4,'AR-MALV','Malviya Nagar','Jaipur',2,3,NULL,'302017',NULL,NULL,NULL,NULL,'Metro','6.00','Y','APPROVED',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,'2026-07-18 20:41:43',NULL,'2026-07-18 20:41:43'),(5,'ZU1','ZZ-ZU1-edited-by-mgr','ZZCity',1,1,'ACM219',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'N','APPROVED','ACM219','ACM218','2026-11-04 07:55:17','ACME001','2026-11-04 07:55:17',NULL,NULL,NULL,0,'APPROVED','ACM219','not needed','ACM219','2026-11-04 13:25:04','ACME001','2026-11-04 13:25:17'),(6,'ZU1X','ZZ-ZU1X','ZZCity',1,1,'ACM219',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'N','PENDING_MANAGER','ACM219',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,'ACM219','2026-11-04 13:25:04','ACM219','2026-11-04 13:25:04'),(7,'ZMG','ZZ-ZMG','ZZCity',1,1,'ACM218',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'N','PENDING_ADMIN','ACM218','ACM218','2026-11-04 07:55:05',NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,'ACM218','2026-11-04 13:25:04','ACM218','2026-11-04 13:25:04'),(8,'ZMGT','ZZ-ZMGT','ZZCity',1,1,'ACM218',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'N','PENDING_ADMIN','ACM218','ACM218','2026-11-04 07:55:05',NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,'ACM218','2026-11-04 13:25:05','ACM218','2026-11-04 13:25:05'),(9,'ZU2','ZZ-ZU2','ZZCity',1,1,'ACM220',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'N','PENDING_MANAGER','ACM220',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,'ACM220','2026-11-04 13:25:05','ACM220','2026-11-04 13:25:05'),(10,'MD-A1','Vastrapur','Ahmedabad',1,1,'ACM205','380015',NULL,NULL,NULL,NULL,'Urban','5.00','Y','APPROVED',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,'2026-11-09 15:16:39'),(11,'MD-A2','Bopal','Ahmedabad',1,1,'ACM205','380058',NULL,NULL,NULL,NULL,'Urban','12.50','Y','APPROVED',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,'2026-11-09 15:16:39'),(12,'MD-A3','Vesu','Surat',1,2,'ACM205','395007',NULL,NULL,NULL,NULL,'Urban','8.00','Y','APPROVED',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,'2026-11-09 15:16:39'),(13,'MD-A4','Vaishali Nagar','Jaipur',2,3,'ACM205','302021',NULL,NULL,NULL,NULL,'Urban','6.00','Y','APPROVED',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,'2026-11-09 15:16:39'),(14,'MD-A5','Sanand','Ahmedabad',1,1,'ACM205','382110',NULL,NULL,NULL,NULL,'Semi-Urban','30.00','Y','APPROVED',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,'2026-11-09 15:16:39');

/*Table structure for table `area_master_approval` */

DROP TABLE IF EXISTS `area_master_approval`;

CREATE TABLE `area_master_approval` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `area_id` bigint NOT NULL,
  `request_type` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'ADD / DELETE',
  `step` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'REQUEST / AUTO / MANAGER / ADMIN / FINAL',
  `action` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'REQUESTED / APPROVED / REJECTED',
  `status_after` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `remarks` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `emp_id` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'who did it (signed-in user)',
  `emp_code` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `emp_name` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `designation_name` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `hierarchy_level` int DEFAULT NULL,
  `role` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `action_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_area_approval_area` (`area_id`),
  CONSTRAINT `fk_area_approval_area` FOREIGN KEY (`area_id`) REFERENCES `area_master` (`oid`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `area_master_approval` */

insert  into `area_master_approval`(`id`,`area_id`,`request_type`,`step`,`action`,`status_after`,`remarks`,`emp_id`,`emp_code`,`emp_name`,`designation_name`,`hierarchy_level`,`role`,`action_at`) values (1,5,'ADD','REQUEST','REQUESTED','PENDING_MANAGER',NULL,'ACM219','ACM219','Test User One','MR',10,'USER','2026-11-04 07:55:05'),(2,6,'ADD','REQUEST','REQUESTED','PENDING_MANAGER',NULL,'ACM219','ACM219','Test User One','MR',10,'USER','2026-11-04 07:55:05'),(3,7,'ADD','REQUEST','REQUESTED','PENDING_ADMIN',NULL,'ACM218','ACM218','Test Manager','ABM',20,'MANAGER','2026-11-04 07:55:05'),(4,7,'ADD','MANAGER','APPROVED','PENDING_ADMIN','Raised by a manager: manager step done','ACM218','ACM218','Test Manager','ABM',20,'MANAGER','2026-11-04 07:55:05'),(5,8,'ADD','REQUEST','REQUESTED','PENDING_ADMIN',NULL,'ACM218','ACM218','Test Manager','ABM',20,'MANAGER','2026-11-04 07:55:05'),(6,8,'ADD','MANAGER','APPROVED','PENDING_ADMIN','Raised by a manager: manager step done','ACM218','ACM218','Test Manager','ABM',20,'MANAGER','2026-11-04 07:55:05'),(7,9,'ADD','REQUEST','REQUESTED','PENDING_MANAGER',NULL,'ACM220','ACM220','Test User Two','MR',10,'USER','2026-11-04 07:55:05'),(8,5,'ADD','MANAGER','APPROVED','PENDING_ADMIN',NULL,'ACM218','ACM218','Test Manager','ABM',20,'MANAGER','2026-11-04 07:55:17'),(9,5,'ADD','FINAL','APPROVED','APPROVED',NULL,'ACME001','ACME001','Super Admin','Super Admin',100,'SUPER_ADMIN','2026-11-04 07:55:17'),(10,5,'DELETE','REQUEST','REQUESTED','PENDING_MANAGER','not needed','ACM219','ACM219','Test User One','MR',10,'USER','2026-11-04 07:55:17'),(11,5,'DELETE','MANAGER','APPROVED','PENDING_ADMIN',NULL,'ACM218','ACM218','Test Manager','ABM',20,'MANAGER','2026-11-04 07:55:17'),(12,5,'DELETE','FINAL','APPROVED','APPROVED',NULL,'ACME001','ACME001','Super Admin','Super Admin',100,'SUPER_ADMIN','2026-11-04 07:55:17');

/*Table structure for table `attendance_rule` */

DROP TABLE IF EXISTS `attendance_rule`;

CREATE TABLE `attendance_rule` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `rule_name` varchar(80) NOT NULL DEFAULT 'All designations',
  `designation_id` int DEFAULT NULL COMMENT 'NULL = every designation; a rule of the designation wins over the general one',
  `apply_types` varchar(200) NOT NULL DEFAULT 'WORKING' COMMENT 'DCR work types (app_dcr_worktype codes, comma list) the call / time conditions are checked on; other types count as present once submitted',
  `min_calls` smallint unsigned NOT NULL DEFAULT '0' COMMENT 'fewer calls than this -> calls_result (0 = not checked)',
  `calls_result` varchar(6) NOT NULL DEFAULT 'ABSENT' COMMENT 'ABSENT / HALF',
  `count_unlisted` tinyint(1) NOT NULL DEFAULT '1' COMMENT 'unlisted check-ins count as calls',
  `min_hours` decimal(4,2) NOT NULL DEFAULT '0.00' COMMENT 'working hours (day start to day end) less than this -> hours_result (0 = not checked)',
  `hours_result` varchar(6) NOT NULL DEFAULT 'HALF' COMMENT 'ABSENT / HALF',
  `late_start_after` time DEFAULT NULL COMMENT 'day started after this time -> late_result',
  `late_result` varchar(6) NOT NULL DEFAULT 'HALF',
  `early_end_before` time DEFAULT NULL COMMENT 'day ended before this time -> early_result',
  `early_result` varchar(6) NOT NULL DEFAULT 'HALF',
  `need_approved` tinyint(1) NOT NULL DEFAULT '0' COMMENT '1 = only an APPROVED DCR counts; 0 = a submitted DCR counts (a draft or rejected DCR never counts)',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(40) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_attrule_des` (`designation_id`,`is_active`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='conditions that decide whether a submitted DCR day counts as present / half day / absent in the Attendance Report';

/*Data for the table `attendance_rule` */

insert  into `attendance_rule`(`id`,`rule_name`,`designation_id`,`apply_types`,`min_calls`,`calls_result`,`count_unlisted`,`min_hours`,`hours_result`,`late_start_after`,`late_result`,`early_end_before`,`early_result`,`need_approved`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,'All designations',NULL,'WORKING',0,'ABSENT',1,'0.00','HALF',NULL,'HALF',NULL,'HALF',0,1,NULL,'2026-11-11 16:54:24',NULL,NULL);

/*Table structure for table `bank_master` */

DROP TABLE IF EXISTS `bank_master`;

CREATE TABLE `bank_master` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `bank_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `bank_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `short_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `display_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_bank_code` (`bank_code`),
  UNIQUE KEY `uk_bank_name` (`bank_name`),
  KEY `idx_active` (`is_active`),
  KEY `idx_display_order` (`display_order`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `bank_master` */

insert  into `bank_master`(`id`,`bank_code`,`bank_name`,`short_name`,`description`,`display_order`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,'SBI','State Bank Of India','SBI',NULL,1,1,'acme','2026-08-04 18:18:06','acme','2026-08-04 18:18:06'),(2,'UCO','UCO Bank','UCO',NULL,2,1,'acme','2026-08-04 18:18:06','acme','2026-08-04 18:18:06');

/*Table structure for table `brand_master` */

DROP TABLE IF EXISTS `brand_master`;

CREATE TABLE `brand_master` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `brand_code` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `brand_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `image_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'relative path, e.g. brandMaster/ab12.png',
  `image_type` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'MIME type as text, e.g. image/png',
  `image_size` bigint DEFAULT NULL COMMENT 'bytes stored',
  `image_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'original file name',
  `thumbnail_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'e.g. brandMaster/thumbnail/ab12_thumb.jpg',
  `thumbnail_type` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'MIME type as text, e.g. image/jpeg',
  `image_is_default` tinyint(1) NOT NULL DEFAULT '0' COMMENT '1 = automatic no-image picture',
  `status` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `created_by` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `updated_by` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_brand_code` (`brand_code`),
  UNIQUE KEY `uk_brand_name` (`brand_name`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `brand_master` */

insert  into `brand_master`(`id`,`brand_code`,`brand_name`,`image_path`,`image_type`,`image_size`,`image_name`,`thumbnail_path`,`thumbnail_type`,`image_is_default`,`status`,`created_at`,`created_by`,`updated_at`,`updated_by`) values (1,'BR-DOLO','Dolo','brandMaster/8c7ebfc25e57437fb5a0548af7139434.png','image/png',73517,'Racon_logo-1-removebg-preview.png','brandMaster/thumbnail/8c7ebfc25e57437fb5a0548af7139434_thumb.png','image/png',0,1,'2026-10-17 06:17:21','ACME001','2026-10-17 06:17:21','ACME001'),(2,'BR-PCM','Paracetamol','brandMaster/6b9bdfafc82e41a2b617d873d3db62f7.jpg','image/jpeg',159190,'card.jpg','brandMaster/thumbnail/6b9bdfafc82e41a2b617d873d3db62f7_thumb.jpg','image/jpeg',0,1,'2026-10-17 06:20:52','ACME001','2026-10-17 06:20:52','ACME001');

/*Table structure for table `category_master` */

DROP TABLE IF EXISTS `category_master`;

CREATE TABLE `category_master` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `category_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `category_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `icon` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime DEFAULT NULL,
  `created_by` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `updated_by` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_category_master_code` (`category_code`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `category_master` */

insert  into `category_master`(`oid`,`category_code`,`category_name`,`description`,`icon`,`status`,`created_at`,`created_by`,`updated_at`,`updated_by`) values (1,'CAT-PREM','Premium','High-value / key accounts','star',1,'2026-07-28 14:25:13','system','2026-07-28 14:25:13','system'),(2,'CAT-STD','Standard','Regular accounts','circle',1,'2026-07-28 14:25:13','system','2026-07-28 14:25:13','system'),(3,'CAT-NEW','New','Recently onboarded','stars',1,'2026-07-28 14:25:13','system','2026-07-28 14:25:13','system'),(5,'CAT-DOC','Doctor','Doctors / medical practitioners','heart-pulse',1,'2026-07-28 15:19:04','system','2026-07-28 15:19:04','system');

/*Table structure for table `client` */

DROP TABLE IF EXISTS `client`;

CREATE TABLE `client` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `client_code` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `client_type_oid` bigint NOT NULL,
  `prefix` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name` varchar(180) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `firm_name` varchar(180) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `degree_oid` bigint DEFAULT NULL,
  `speciality_oid` bigint DEFAULT NULL,
  `category_oid` bigint DEFAULT NULL,
  `route_oid` bigint DEFAULT NULL,
  `area_oid` bigint DEFAULT NULL,
  `address` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mobile` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dob` date DEFAULT NULL,
  `anniversary` date DEFAULT NULL,
  `drug_license_no` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `gst_no` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `remarks` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Y',
  `created_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_client_code` (`client_code`),
  KEY `ix_client_type` (`client_type_oid`),
  KEY `ix_client_area` (`area_oid`),
  KEY `ix_client_route` (`route_oid`),
  KEY `ix_client_status` (`status`),
  CONSTRAINT `fk_client_type` FOREIGN KEY (`client_type_oid`) REFERENCES `client_type` (`oid`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `client` */

insert  into `client`(`oid`,`client_code`,`client_type_oid`,`prefix`,`name`,`firm_name`,`degree_oid`,`speciality_oid`,`category_oid`,`route_oid`,`area_oid`,`address`,`city`,`mobile`,`email`,`dob`,`anniversary`,`drug_license_no`,`gst_no`,`remarks`,`status`,`created_on`,`updated_on`) values (1,'CL-D001',1,'Dr.','Kiran Patel',NULL,1,1,1,1,1,'Navrangpura','Ahmedabad','9820011111','kpatel@acme.com',NULL,NULL,NULL,NULL,NULL,'Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(2,'CL-D002',1,'Dr.','Meena Desai',NULL,2,2,2,1,2,'Satellite','Ahmedabad','9820022222','mdesai@acme.com',NULL,NULL,NULL,NULL,NULL,'Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(3,'CL-C001',2,NULL,'Surat Medical Store','Surat Medical & General',NULL,NULL,1,2,3,'Adajan','Surat','9820033333',NULL,NULL,NULL,NULL,NULL,NULL,'Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(4,'CL-S001',3,NULL,'Jaipur Distributors','Jaipur Pharma Distributors',NULL,NULL,1,3,4,'Malviya Nagar','Jaipur','9810044444',NULL,NULL,NULL,NULL,NULL,NULL,'Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(9,'CL-D0013',1,'Dr.','Kiran Patel',NULL,1,1,1,1,1,'Navrangpura','Ahmedabad','9820011111','kpatel@acme.com',NULL,NULL,NULL,NULL,NULL,'Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(10,'CL-D0023',1,'Dr.','Meena Desai',NULL,2,2,2,1,2,'Satellite','Ahmedabad','9820022222','mdesai@acme.com',NULL,NULL,NULL,NULL,NULL,'Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(11,'CL-C0013',2,NULL,'Surat Medical Store','Surat Medical & General',NULL,NULL,1,2,3,'Adajan','Surat','9820033333',NULL,NULL,NULL,NULL,NULL,NULL,'Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(12,'CL-S0013',3,NULL,'Jaipur Distributors','Jaipur Pharma Distributors',NULL,NULL,1,3,4,'Malviya Nagar','Jaipur','9810044444',NULL,NULL,NULL,NULL,NULL,NULL,'Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(13,'CL-D0011',1,'Dr.','Kiran Patel',NULL,1,1,1,1,1,'Navrangpura','Ahmedabad','9820011111','kpatel@acme.com',NULL,NULL,NULL,NULL,NULL,'Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(14,'CL-D0021',1,'Dr.','Meena Desai',NULL,2,2,2,1,2,'Satellite','Ahmedabad','9820022222','mdesai@acme.com',NULL,NULL,NULL,NULL,NULL,'Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(15,'CL-C0011',2,NULL,'Surat Medical Store','Surat Medical & General',NULL,NULL,1,2,3,'Adajan','Surat','9820033333',NULL,NULL,NULL,NULL,NULL,NULL,'Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(16,'CL-S0011',3,NULL,'Jaipur Distributors','Jaipur Pharma Distributors',NULL,NULL,1,3,4,'Malviya Nagar','Jaipur','9810044444',NULL,NULL,NULL,NULL,NULL,NULL,'Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(17,'CL-D0010',1,'Dr.','Kiran Patel',NULL,1,1,1,1,1,'Navrangpura','Ahmedabad','9820011111','kpatel@acme.com',NULL,NULL,NULL,NULL,NULL,'Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(18,'CL-D0020',1,'Dr.','Meena Desai',NULL,2,2,2,1,2,'Satellite','Ahmedabad','9820022222','mdesai@acme.com',NULL,NULL,NULL,NULL,NULL,'Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(19,'CL-C00110',2,NULL,'Surat Medical Store','Surat Medical & General',NULL,NULL,1,2,3,'Adajan','Surat','9820033333',NULL,NULL,NULL,NULL,NULL,NULL,'Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(20,'CL-S0010',3,NULL,'Jaipur Distributors','Jaipur Pharma Distributors',NULL,NULL,1,3,4,'Malviya Nagar','Jaipur','9810044444',NULL,NULL,NULL,NULL,NULL,NULL,'Y','2026-07-18 20:41:43','2026-07-18 20:41:43');

/*Table structure for table `client_master` */

DROP TABLE IF EXISTS `client_master`;

CREATE TABLE `client_master` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `client_code` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `salutation` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'value from salutation_master, e.g. Dr.',
  `client_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `client_type_id` bigint DEFAULT NULL COMMENT '-> client_type.oid (Doctor / Chemist / Stockist ...)',
  `category_id` bigint DEFAULT NULL COMMENT '-> category_master.oid',
  `sub_category` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `speciality_id` bigint DEFAULT NULL COMMENT '-> speciality_master.oid',
  `sub_speciality` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `degree_id` bigint unsigned DEFAULT NULL COMMENT '-> degree_master.id',
  `qualification` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `designation` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_prescriber` tinyint(1) NOT NULL DEFAULT '0',
  `experience_years` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mapped_emp_code` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `state_id` bigint DEFAULT NULL COMMENT '-> state_master.oid',
  `district_id` bigint DEFAULT NULL COMMENT '-> district.oid',
  `city_id` bigint DEFAULT NULL COMMENT '-> city_master.oid (Area master)',
  `locality_type` enum('Urban','Semi-Urban','Rural') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pin_code` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `address` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `landmark` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `has_geo_tag` tinyint(1) NOT NULL DEFAULT '0',
  `gps_address` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'address of the tagged location',
  `sitting_place` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Clinic/Hospital/etc',
  `property_name` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `star_rating` tinyint unsigned NOT NULL DEFAULT '0',
  `visit_frequency` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `visit_days` set('MON','TUE','WED','THU','FRI','SAT','SUN') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `preferred_visit_time` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `patients_per_day` smallint unsigned NOT NULL DEFAULT '0',
  `no_of_machines` smallint unsigned NOT NULL DEFAULT '0',
  `is_multi_location` tinyint(1) NOT NULL DEFAULT '0',
  `is_pool_client` tinyint(1) NOT NULL DEFAULT '0',
  `mapped_campaign_code` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mobile_number_1` varchar(15) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mobile_number_2` varchar(15) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `contact_person_1_name` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `contact_person_1_mobile` varchar(15) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `contact_person_2_name` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `contact_person_2_mobile` varchar(15) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `gender` enum('Male','Female','Other') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `anniversary_date` date DEFAULT NULL,
  `spouse_date_of_birth` date DEFAULT NULL,
  `gst_number` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pan_number` char(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `aadhaar_number` char(12) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `drug_license_no` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `medical_registration_no` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `photo_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `photo_thumbnail_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `extra_info_1` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `extra_info_2` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `extra_info_3` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `is_delete_requested` tinyint(1) NOT NULL DEFAULT '0',
  `delete_status` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'PENDING_MANAGER / PENDING_ADMIN / APPROVED / REJECTED',
  `delete_requested_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `delete_request_reason` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_approved` tinyint(1) NOT NULL DEFAULT '0',
  `approval_status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDING_MANAGER' COMMENT 'PENDING_MANAGER / PENDING_ADMIN / APPROVED / REJECTED',
  `add_requested_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'who asked for the client (create / resubmit)',
  `manager_approved_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `manager_approved_on` datetime DEFAULT NULL,
  `approved_by_emp_code` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `approved_on` datetime DEFAULT NULL,
  `rejected_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `rejected_on` datetime DEFAULT NULL,
  `reject_reason` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `has_fund_support` tinyint(1) NOT NULL DEFAULT '0',
  `created_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `tagged_at` datetime DEFAULT NULL,
  `tagged_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_client_master_code` (`client_code`),
  KEY `idx_client_master_name` (`client_name`),
  KEY `idx_client_master_emp` (`mapped_emp_code`),
  KEY `idx_client_master_state` (`state_id`),
  KEY `idx_client_master_district` (`district_id`),
  KEY `idx_client_master_city` (`city_id`),
  KEY `idx_client_master_category` (`category_id`),
  KEY `idx_client_master_speciality` (`speciality_id`),
  KEY `idx_client_master_active` (`is_active`),
  KEY `fk_cm_client_type` (`client_type_id`),
  KEY `fk_cm_degree` (`degree_id`),
  KEY `idx_client_master_approval` (`approval_status`),
  CONSTRAINT `fk_cm_category` FOREIGN KEY (`category_id`) REFERENCES `category_master` (`oid`),
  CONSTRAINT `fk_cm_city` FOREIGN KEY (`city_id`) REFERENCES `area_master` (`oid`),
  CONSTRAINT `fk_cm_client_type` FOREIGN KEY (`client_type_id`) REFERENCES `client_type` (`oid`),
  CONSTRAINT `fk_cm_degree` FOREIGN KEY (`degree_id`) REFERENCES `degree_master` (`id`),
  CONSTRAINT `fk_cm_district` FOREIGN KEY (`district_id`) REFERENCES `district` (`oid`),
  CONSTRAINT `fk_cm_emp` FOREIGN KEY (`mapped_emp_code`) REFERENCES `emp_detail` (`emp_id`),
  CONSTRAINT `fk_cm_speciality` FOREIGN KEY (`speciality_id`) REFERENCES `speciality_master` (`oid`),
  CONSTRAINT `fk_cm_state` FOREIGN KEY (`state_id`) REFERENCES `state_master` (`oid`)
) ENGINE=InnoDB AUTO_INCREMENT=52 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `client_master` */

insert  into `client_master`(`id`,`client_code`,`salutation`,`client_name`,`client_type_id`,`category_id`,`sub_category`,`speciality_id`,`sub_speciality`,`degree_id`,`qualification`,`designation`,`is_prescriber`,`experience_years`,`mapped_emp_code`,`state_id`,`district_id`,`city_id`,`locality_type`,`pin_code`,`address`,`landmark`,`latitude`,`longitude`,`has_geo_tag`,`gps_address`,`sitting_place`,`property_name`,`star_rating`,`visit_frequency`,`visit_days`,`preferred_visit_time`,`patients_per_day`,`no_of_machines`,`is_multi_location`,`is_pool_client`,`mapped_campaign_code`,`mobile_number_1`,`mobile_number_2`,`email`,`contact_person_1_name`,`contact_person_1_mobile`,`contact_person_2_name`,`contact_person_2_mobile`,`gender`,`date_of_birth`,`anniversary_date`,`spouse_date_of_birth`,`gst_number`,`pan_number`,`aadhaar_number`,`drug_license_no`,`medical_registration_no`,`photo_path`,`photo_thumbnail_path`,`remarks`,`extra_info_1`,`extra_info_2`,`extra_info_3`,`is_active`,`is_delete_requested`,`delete_status`,`delete_requested_by`,`delete_request_reason`,`is_approved`,`approval_status`,`add_requested_by`,`manager_approved_by`,`manager_approved_on`,`approved_by_emp_code`,`approved_on`,`rejected_by`,`rejected_on`,`reject_reason`,`has_fund_support`,`created_by`,`updated_by`,`created_on`,`updated_on`,`tagged_at`,`tagged_by`) values (1,'CL-D001','Mrs.','Dr. Kiran Patel',1,1,NULL,1,NULL,1,NULL,NULL,0,NULL,NULL,1,NULL,1,NULL,NULL,'Navrangpura',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9820011111',NULL,'kpatel@acme.com',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'clientPhoto/51b6a4a8486a48199117a4a5d13cefe0.png','clientPhoto/thumbnail/51b6a4a8486a48199117a4a5d13cefe0_thumb.png',NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','import',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'import','ACME001','2026-07-18 20:41:43','2026-10-19 14:39:11',NULL,NULL),(2,'CL-D002',NULL,'Dr. Meena Desai',1,2,NULL,2,NULL,NULL,NULL,NULL,0,NULL,NULL,1,NULL,2,NULL,NULL,'Satellite',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9820022222',NULL,'mdesai@acme.com',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','import',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'import',NULL,'2026-07-18 20:41:43','2026-10-19 14:39:11',NULL,NULL),(3,'CL-C001',NULL,'Surat Medical Store',2,1,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,1,NULL,3,NULL,NULL,'Adajan',NULL,NULL,NULL,0,NULL,NULL,'Surat Medical & General',0,NULL,NULL,NULL,0,0,0,0,NULL,'9820033333',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','import',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'import',NULL,'2026-07-18 20:41:43','2026-10-19 14:39:11',NULL,NULL),(4,'CL-S001',NULL,'Jaipur Distributors',3,1,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,2,NULL,4,NULL,NULL,'Malviya Nagar',NULL,NULL,NULL,0,NULL,NULL,'Jaipur Pharma Distributors',0,NULL,NULL,NULL,0,0,0,0,NULL,'9810044444',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','import',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'import',NULL,'2026-07-18 20:41:43','2026-10-19 14:39:11',NULL,NULL),(9,'CL-D0013',NULL,'Dr. Kiran Patel',1,1,NULL,1,NULL,1,NULL,NULL,0,NULL,NULL,1,NULL,1,NULL,NULL,'Navrangpura',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9820011111',NULL,'kpatel@acme.com',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,'PENDING_ADMIN','ACME001','123',1,'APPROVED','import',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'import',NULL,'2026-07-18 20:41:43','2026-10-19 14:39:11',NULL,NULL),(10,'CL-D0023',NULL,'Dr. Meena Desai',1,2,NULL,2,NULL,NULL,NULL,NULL,0,NULL,NULL,1,NULL,2,NULL,NULL,'Satellite',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9820022222',NULL,'mdesai@acme.com',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','import',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'import',NULL,'2026-07-18 20:41:43','2026-10-19 14:39:11',NULL,NULL),(11,'CL-C0013',NULL,'Surat Medical Store',2,1,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,1,NULL,3,NULL,NULL,'Adajan',NULL,NULL,NULL,0,NULL,NULL,'Surat Medical & General',0,NULL,NULL,NULL,0,0,0,0,NULL,'9820033333',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','import',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'import',NULL,'2026-07-18 20:41:43','2026-10-19 14:39:11',NULL,NULL),(12,'CL-S0013',NULL,'Jaipur Distributors',3,1,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,2,NULL,4,NULL,NULL,'Malviya Nagar',NULL,NULL,NULL,0,NULL,NULL,'Jaipur Pharma Distributors',0,NULL,NULL,NULL,0,0,0,0,NULL,'9810044444',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','import',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'import',NULL,'2026-07-18 20:41:43','2026-10-19 14:39:11',NULL,NULL),(13,'CL-D0011',NULL,'Dr. Kiran Patel',1,1,NULL,1,NULL,1,NULL,NULL,0,NULL,NULL,1,NULL,1,NULL,NULL,'Navrangpura',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9820011111',NULL,'kpatel@acme.com',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','import',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'import',NULL,'2026-07-18 20:41:43','2026-10-19 14:39:11',NULL,NULL),(14,'CL-D0021',NULL,'Dr. Meena Desai',1,2,NULL,2,NULL,NULL,NULL,NULL,0,NULL,NULL,1,NULL,2,NULL,NULL,'Satellite',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9820022222',NULL,'mdesai@acme.com',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','import',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'import',NULL,'2026-07-18 20:41:43','2026-10-19 14:39:11',NULL,NULL),(15,'CL-C0011',NULL,'Surat Medical Store',2,1,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,1,NULL,3,NULL,NULL,'Adajan',NULL,NULL,NULL,0,NULL,NULL,'Surat Medical & General',0,NULL,NULL,NULL,0,0,0,0,NULL,'9820033333',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','import',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'import',NULL,'2026-07-18 20:41:43','2026-10-19 14:39:11',NULL,NULL),(16,'CL-S0011',NULL,'Jaipur Distributors',3,1,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,2,NULL,4,NULL,NULL,'Malviya Nagar',NULL,NULL,NULL,0,NULL,NULL,'Jaipur Pharma Distributors',0,NULL,NULL,NULL,0,0,0,0,NULL,'9810044444',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','import',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'import',NULL,'2026-07-18 20:41:43','2026-10-19 14:39:11',NULL,NULL),(17,'CL-D0010',NULL,'Dr. Kiran Patel',1,1,NULL,1,NULL,1,NULL,NULL,0,NULL,NULL,1,NULL,1,NULL,NULL,'Navrangpura',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9820011111',NULL,'kpatel@acme.com',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','import',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'import',NULL,'2026-07-18 20:41:43','2026-10-19 14:39:11',NULL,NULL),(18,'CL-D0020',NULL,'Dr. Meena Desai',1,2,NULL,2,NULL,NULL,NULL,NULL,0,NULL,NULL,1,NULL,2,NULL,NULL,'Satellite',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9820022222',NULL,'mdesai@acme.com',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','import',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'import',NULL,'2026-07-18 20:41:43','2026-10-19 14:39:11',NULL,NULL),(19,'CL-C00110',NULL,'Surat Medical Store',2,1,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,1,NULL,3,NULL,NULL,'Adajan',NULL,NULL,NULL,0,NULL,NULL,'Surat Medical & General',0,NULL,NULL,NULL,0,0,0,0,NULL,'9820033333',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','import',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'import',NULL,'2026-07-18 20:41:43','2026-10-19 14:39:11',NULL,NULL),(20,'CL-S0010',NULL,'Jaipur Distributors',3,1,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,2,NULL,4,NULL,NULL,'Malviya Nagar',NULL,NULL,NULL,0,NULL,NULL,'Jaipur Pharma Distributors',0,NULL,NULL,NULL,0,0,0,0,NULL,'9810044444',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','import',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'import',NULL,'2026-07-18 20:41:43','2026-10-19 14:39:11',NULL,NULL),(21,'DO00001','Dr.','Anil Sharma',1,3,NULL,1,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,1,1,'Urban','380009',NULL,NULL,'25.5108421','86.5705374',1,NULL,NULL,NULL,5,'Weekly','MON,WED,THU',NULL,1,12,1,1,NULL,'9973276457',NULL,NULL,NULL,NULL,NULL,NULL,'Male',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'clientPhoto/ecda2e0dccc24c56b05e54a4b26573f4.png','clientPhoto/thumbnail/ecda2e0dccc24c56b05e54a4b26573f4_thumb.png',NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205','ACME001','2026-10-19 10:11:00','ACME001','2026-10-19 10:11:00',NULL,NULL,NULL,0,'ACM205','ACME001','2026-10-19 15:40:10','2026-10-19 15:42:55',NULL,NULL),(22,'MD-CLIENT-MD-A1-2','Dr.','Client Vastrapur 2',4,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,10,NULL,'380015','2, Main Road, Vastrapur, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001042',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(23,'MD-PARTY-MD-A1-2',NULL,'Party Vastrapur 2',6,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,10,NULL,'380015','2, Main Road, Vastrapur, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001062',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(24,'MD-RETAILER-MD-A1-2',NULL,'Retailer Vastrapur 2',5,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,10,NULL,'380015','2, Main Road, Vastrapur, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001052',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(25,'MD-CLIENT-MD-A1-1','Dr.','Client Vastrapur 1',4,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,10,NULL,'380015','1, Main Road, Vastrapur, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001041',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(26,'MD-PARTY-MD-A1-1',NULL,'Party Vastrapur 1',6,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,10,NULL,'380015','1, Main Road, Vastrapur, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001061',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(27,'MD-RETAILER-MD-A1-1',NULL,'Retailer Vastrapur 1',5,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,10,NULL,'380015','1, Main Road, Vastrapur, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001051',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(28,'MD-CLIENT-MD-A2-2','Dr.','Client Bopal 2',4,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,11,NULL,'380058','2, Main Road, Bopal, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001142',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(29,'MD-PARTY-MD-A2-2',NULL,'Party Bopal 2',6,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,11,NULL,'380058','2, Main Road, Bopal, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001162',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(30,'MD-RETAILER-MD-A2-2',NULL,'Retailer Bopal 2',5,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,11,NULL,'380058','2, Main Road, Bopal, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001152',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(31,'MD-CLIENT-MD-A2-1','Dr.','Client Bopal 1',4,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,11,NULL,'380058','1, Main Road, Bopal, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001141',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(32,'MD-PARTY-MD-A2-1',NULL,'Party Bopal 1',6,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,11,NULL,'380058','1, Main Road, Bopal, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001161',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(33,'MD-RETAILER-MD-A2-1',NULL,'Retailer Bopal 1',5,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,11,NULL,'380058','1, Main Road, Bopal, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001151',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(34,'MD-CLIENT-MD-A3-2','Dr.','Client Vesu 2',4,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,12,NULL,'395007','2, Main Road, Vesu, Surat',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001242',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(35,'MD-PARTY-MD-A3-2',NULL,'Party Vesu 2',6,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,12,NULL,'395007','2, Main Road, Vesu, Surat',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001262',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(36,'MD-RETAILER-MD-A3-2',NULL,'Retailer Vesu 2',5,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,12,NULL,'395007','2, Main Road, Vesu, Surat',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001252',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(37,'MD-CLIENT-MD-A3-1','Dr.','Client Vesu 1',4,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,12,NULL,'395007','1, Main Road, Vesu, Surat',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001241',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(38,'MD-PARTY-MD-A3-1',NULL,'Party Vesu 1',6,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,12,NULL,'395007','1, Main Road, Vesu, Surat',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001261',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(39,'MD-RETAILER-MD-A3-1',NULL,'Retailer Vesu 1',5,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,12,NULL,'395007','1, Main Road, Vesu, Surat',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001251',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(40,'MD-CLIENT-MD-A4-2','Dr.','Client Vaishali Nagar 2',4,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',2,NULL,13,NULL,'302021','2, Main Road, Vaishali Nagar, Jaipur',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001342',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(41,'MD-PARTY-MD-A4-2',NULL,'Party Vaishali Nagar 2',6,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',2,NULL,13,NULL,'302021','2, Main Road, Vaishali Nagar, Jaipur',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001362',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(42,'MD-RETAILER-MD-A4-2',NULL,'Retailer Vaishali Nagar 2',5,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',2,NULL,13,NULL,'302021','2, Main Road, Vaishali Nagar, Jaipur',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001352',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(43,'MD-CLIENT-MD-A4-1','Dr.','Client Vaishali Nagar 1',4,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',2,NULL,13,NULL,'302021','1, Main Road, Vaishali Nagar, Jaipur',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001341',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(44,'MD-PARTY-MD-A4-1',NULL,'Party Vaishali Nagar 1',6,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',2,NULL,13,NULL,'302021','1, Main Road, Vaishali Nagar, Jaipur',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001361',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(45,'MD-RETAILER-MD-A4-1',NULL,'Retailer Vaishali Nagar 1',5,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',2,NULL,13,NULL,'302021','1, Main Road, Vaishali Nagar, Jaipur',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001351',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(46,'MD-CLIENT-MD-A5-2','Dr.','Client Sanand 2',4,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,14,NULL,'382110','2, Main Road, Sanand, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001442',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(47,'MD-PARTY-MD-A5-2',NULL,'Party Sanand 2',6,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,14,NULL,'382110','2, Main Road, Sanand, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001462',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(48,'MD-RETAILER-MD-A5-2',NULL,'Retailer Sanand 2',5,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,14,NULL,'382110','2, Main Road, Sanand, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001452',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(49,'MD-CLIENT-MD-A5-1','Dr.','Client Sanand 1',4,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,14,NULL,'382110','1, Main Road, Sanand, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001441',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(50,'MD-PARTY-MD-A5-1',NULL,'Party Sanand 1',6,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,14,NULL,'382110','1, Main Road, Sanand, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001461',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL),(51,'MD-RETAILER-MD-A5-1',NULL,'Retailer Sanand 1',5,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,'ACM205',1,NULL,14,NULL,'382110','1, Main Road, Sanand, Ahmedabad',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,NULL,NULL,0,0,0,0,NULL,'9000001451',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,NULL,NULL,NULL,1,'APPROVED','ACM205',NULL,NULL,'ACM205','2026-11-09 15:16:39',NULL,NULL,NULL,0,'ACM205',NULL,'2026-11-09 15:16:39','2026-11-09 15:16:39',NULL,NULL);

/*Table structure for table `client_master_approval` */

DROP TABLE IF EXISTS `client_master_approval`;

CREATE TABLE `client_master_approval` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `client_id` bigint NOT NULL,
  `request_type` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'ADD / DELETE',
  `step` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'REQUEST / MANAGER / ADMIN / FINAL / AUTO',
  `action` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'REQUESTED / APPROVED / REJECTED',
  `status_after` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'request status after this action',
  `remarks` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'reason for a delete request or a rejection',
  `emp_id` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'signed-in user at that moment',
  `emp_code` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `emp_name` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `designation_name` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `hierarchy_level` int DEFAULT NULL,
  `role` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `action_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_cma_client` (`client_id`,`action_at`),
  KEY `idx_cma_emp` (`emp_id`),
  CONSTRAINT `fk_cma_client` FOREIGN KEY (`client_id`) REFERENCES `client_master` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `client_master_approval` */

insert  into `client_master_approval`(`id`,`client_id`,`request_type`,`step`,`action`,`status_after`,`remarks`,`emp_id`,`emp_code`,`emp_name`,`designation_name`,`hierarchy_level`,`role`,`action_at`) values (1,21,'ADD','REQUEST','REQUESTED','PENDING_MANAGER',NULL,'ACM205','ACM205','Prince','Administrator',1,'USER','2026-10-19 10:10:11'),(2,21,'ADD','FINAL','APPROVED','APPROVED',NULL,'ACME001','ACME001','Super Admin','Super Admin',21,'SUPER_ADMIN','2026-10-19 10:11:00');

/*Table structure for table `client_master_child` */

DROP TABLE IF EXISTS `client_master_child`;

CREATE TABLE `client_master_child` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `client_id` bigint NOT NULL,
  `mapped_emp_code` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `instagram_handle` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `facebook_handle` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `twitter_handle` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_client_master_child_client` (`client_id`),
  KEY `idx_client_master_child_emp` (`mapped_emp_code`),
  CONSTRAINT `fk_cmc_client` FOREIGN KEY (`client_id`) REFERENCES `client_master` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `client_master_child` */

/*Table structure for table `client_retag_request` */

DROP TABLE IF EXISTS `client_retag_request`;

CREATE TABLE `client_retag_request` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `client_id` bigint unsigned NOT NULL,
  `requested_by` varchar(40) NOT NULL,
  `manager_id` varchar(40) DEFAULT NULL,
  `requested_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `new_lat` decimal(10,7) NOT NULL,
  `new_lng` decimal(10,7) NOT NULL,
  `new_address` varchar(500) DEFAULT NULL,
  `old_lat` decimal(10,7) DEFAULT NULL,
  `old_lng` decimal(10,7) DEFAULT NULL,
  `old_address` varchar(500) DEFAULT NULL,
  `moved_m` int DEFAULT NULL COMMENT 'metres between the old and the new tag',
  `reason` varchar(300) DEFAULT NULL,
  `status` varchar(10) NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING / APPROVED / REJECTED',
  `decided_by` varchar(40) DEFAULT NULL,
  `decided_at` datetime DEFAULT NULL,
  `decision_remarks` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_retag_status` (`status`,`requested_at`),
  KEY `ix_retag_client` (`client_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='a request to (re)tag the location of a client; approved by the manager / admin';

/*Data for the table `client_retag_request` */

/*Table structure for table `client_type` */

DROP TABLE IF EXISTS `client_type`;

CREATE TABLE `client_type` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `type_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `type_name` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `singular_label` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `plural_label` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `dcr_tab` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'DCR check-in tab this client type belongs to: CLIENT / RETAILER / PARTY (tab codes are fixed, only their labels change)',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_ctype_code` (`type_code`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `client_type` */

insert  into `client_type`(`oid`,`type_code`,`type_name`,`singular_label`,`plural_label`,`dcr_tab`,`is_active`,`created_on`) values (1,'DOC','Doctor','Doctor','Doctors','CLIENT',1,'2026-07-18 20:41:43'),(2,'CHM','Chemist','Chemist','Chemists','RETAILER',1,'2026-07-18 20:41:43'),(3,'STK','Stockist','Stockist','Stockists','PARTY',1,'2026-07-18 20:41:43'),(4,'CLIENT','Client','Client','Clients','CLIENT',1,'2026-11-09 15:16:39'),(5,'RETAILER','Retailer','Retailer','Retailers','RETAILER',1,'2026-11-09 15:16:39'),(6,'PARTY','Party','Party','Parties','PARTY',1,'2026-11-09 15:16:39');

/*Table structure for table `code_sequence` */

DROP TABLE IF EXISTS `code_sequence`;

CREATE TABLE `code_sequence` (
  `seq_name` varchar(50) NOT NULL,
  `next_val` bigint unsigned NOT NULL DEFAULT '0' COMMENT 'last handed-out value',
  PRIMARY KEY (`seq_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `code_sequence` */

insert  into `code_sequence`(`seq_name`,`next_val`) values ('emp_code',220);

/*Table structure for table `company_menu_self` */

DROP TABLE IF EXISTS `company_menu_self`;

CREATE TABLE `company_menu_self` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `parent_id` bigint DEFAULT NULL,
  `emp_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `base_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `menu_type` enum('WEB','APP','BOTH') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'WEB',
  `label` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(160) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `icon` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `page` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `href` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `target` enum('_SELF','_BLANK') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT '_SELF',
  `badge` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'New',
  `badge_color` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `is_visible` tinyint DEFAULT '1',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_menu` (`emp_id`,`parent_id`,`is_active`,`sort_order`),
  KEY `idx_parent_sort` (`parent_id`,`sort_order`),
  CONSTRAINT `fk_menu_parent` FOREIGN KEY (`parent_id`) REFERENCES `company_menu_self` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=735 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `company_menu_self` */

insert  into `company_menu_self`(`id`,`parent_id`,`emp_id`,`base_url`,`menu_type`,`label`,`title`,`icon`,`page`,`href`,`target`,`badge`,`badge_color`,`sort_order`,`is_visible`,`is_active`,`description`,`created_at`,`updated_at`) values (1,NULL,'ACME001','https://sfaexpert.com','BOTH','Dashboard','Dashboard','speedometer2','dashboard','dashboard.html','_SELF','New',NULL,3,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:36'),(2,NULL,'ACME001','https://sfaexpert.com','WEB','Masters',NULL,'collection',NULL,NULL,'_SELF','New',NULL,0,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 14:35:59'),(3,NULL,'ACME001','https://sfaexpert.com','WEB','Administration',NULL,'shield-lock',NULL,NULL,'_SELF','New',NULL,11,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:36'),(4,NULL,'ACME001','https://sfaexpert.com','WEB','Reports',NULL,'bar-chart-line',NULL,NULL,'_SELF','New',NULL,10,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:36'),(10,2,'ACME001','https://sfaexpert.com','WEB','Geography',NULL,'geo',NULL,NULL,'_SELF','New',NULL,0,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:41'),(11,2,'ACME001','https://sfaexpert.com','WEB','Parties',NULL,'people',NULL,NULL,'_SELF','New',NULL,1,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:41'),(12,2,'ACME001','https://sfaexpert.com','WEB','Catalog',NULL,'box-seam',NULL,NULL,'_SELF','New',NULL,2,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:41'),(20,3,'ACME001','https://sfaexpert.com','WEB','People',NULL,'person-badge',NULL,NULL,'_SELF','New',NULL,0,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:36'),(21,3,'ACME001','https://sfaexpert.com','WEB','Preferences',NULL,'sliders',NULL,NULL,'_SELF','New',NULL,1,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:36'),(100,10,'ACME001','https://sfaexpert.com','WEB','Area','Area Master','geo-alt','area','master/area.html','_SELF','New',NULL,6,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:41'),(101,10,'ACME001','https://sfaexpert.com','WEB','Route','Route Master','signpost-2','route','master/route.html','_SELF','New',NULL,7,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:41'),(102,10,'ACME001','https://sfaexpert.com','WEB','Route-Area Map','Route-Area Mapping','diagram-3','routearea','master/route-area.html','_SELF','New',NULL,8,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:41'),(103,10,'ACME001','https://sfaexpert.com','WEB','Country','Country Master','flag','country','master/country.html','_SELF','New',NULL,4,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:41'),(104,10,'ACME001','https://sfaexpert.com','WEB','Division','Division Master','diagram-3','division','master/division.html','_SELF','New',NULL,0,1,1,'<b>Division</b> is the top of the geography hierarchy.<br/>Division &rarr; Zone &rarr; State &rarr; HQ &rarr; City.','2026-08-03 13:57:09','2026-08-05 13:38:41'),(105,10,'ACME001','https://sfaexpert.com','WEB','Zone','Zone Master','map','zone','master/zone.html','_SELF','New',NULL,1,1,1,'<b>Zone</b> groups states/regions under a <b>Division</b>.','2026-08-03 13:57:09','2026-08-05 13:38:41'),(106,10,'ACME001','https://sfaexpert.com','WEB','State','State Master','signpost','state','master/state.html','_SELF','New',NULL,2,1,1,'<b>State</b> belongs to a <b>Country</b> and can be assigned a <b>Zone</b>-mapped region.<br/>Nepal states drive the DCR report\'s Nepali-date behaviour.','2026-08-03 13:57:09','2026-08-05 13:38:41'),(107,10,'ACME001','https://sfaexpert.com','WEB','HQ','HQ Master','building','hq','master/hq.html','_SELF','New',NULL,3,1,1,'<b>HQ</b> (headquarters/district) belongs to a <b>State</b> and is the parent of City/Area.','2026-08-03 13:57:09','2026-08-05 13:38:41'),(110,11,'ACME001','https://sfaexpert.com','WEB','Client Type','Client Type Master','tags','clienttype','master/client-type.html','_SELF','New',NULL,0,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:41'),(111,11,'ACME001','https://sfaexpert.com','WEB','Client','Client Master','person-vcard','client','master/client.html','_SELF','New',NULL,1,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:41'),(120,12,'ACME001','https://sfaexpert.com','WEB','Products','Products Master','boxes','products','master/products.html','_SELF','New',NULL,0,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:41'),(121,12,'ACME001','https://sfaexpert.com','WEB','Category','Category Master','bookmarks','categorymaster','master/category-master.html','_SELF','New',NULL,1,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:41'),(122,12,'ACME001','https://sfaexpert.com','WEB','Speciality','Speciality Master','clipboard2-pulse','specialitymaster','master/speciality-master.html','_SELF','New',NULL,2,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:41'),(123,12,'ACME001',NULL,'WEB','Degree',NULL,'mortarboard','degreemaster','master/degree-master.html','_SELF','New',NULL,3,1,1,NULL,'2026-08-04 17:57:42','2026-08-05 13:38:41'),(124,12,'ACME001',NULL,'WEB','Item Type',NULL,'capsule','itemtypemaster','master/item-type-master.html','_SELF','New',NULL,4,1,1,NULL,'2026-08-04 18:07:59','2026-08-05 13:38:41'),(125,12,'ACME001',NULL,'WEB','Bank',NULL,'bank','bankmaster','master/bank-master.html','_SELF','New',NULL,5,1,1,NULL,'2026-08-04 18:14:48','2026-08-05 13:38:41'),(126,12,'ACME001',NULL,'WEB','Image Type',NULL,'image','imagetypemaster','master/image-type-master.html','_SELF','New',NULL,6,1,1,NULL,'2026-08-04 18:22:11','2026-08-05 13:38:41'),(127,12,'ACME001',NULL,'WEB','Meeting Type',NULL,'calendar-event','meetingtypemaster','master/meeting-type-master.html','_SELF','New',NULL,7,1,1,NULL,'2026-08-04 21:12:51','2026-08-05 13:38:41'),(128,12,'ACME001',NULL,'WEB','Travel Type',NULL,'airplane','traveltypemaster','master/travel-type-master.html','_SELF','New',NULL,8,1,1,NULL,'2026-08-05 10:33:29','2026-08-05 13:38:41'),(129,12,'ACME001',NULL,'WEB','Sponsorship Type',NULL,'award','sponsorshiptypemaster','master/sponsorship-type-master.html','_SELF','New',NULL,9,1,1,NULL,'2026-08-05 10:37:44','2026-08-05 13:38:41'),(130,12,'ACME001',NULL,'WEB','Document',NULL,'file-earmark-text','documentmaster','master/document-master.html','_SELF','New',NULL,10,1,1,NULL,'2026-08-05 10:37:44','2026-08-05 13:38:41'),(131,11,'ACME001',NULL,'WEB','Visit Type',NULL,'signpost-split','visittype','master/visit-type.html','_SELF','New',NULL,2,1,1,NULL,'2026-08-05 10:48:29','2026-08-05 13:38:41'),(132,11,'ACME001',NULL,'WEB','Activity Type',NULL,'clipboard2-pulse','activitytype','master/activity-type.html','_SELF','New',NULL,3,1,1,NULL,'2026-08-05 10:48:29','2026-08-05 13:38:42'),(133,10,'ACME001',NULL,'WEB','HQ Group',NULL,'collection','hqgroupmaster','master/hq-group-master.html','_SELF','New',NULL,5,1,1,NULL,'2026-08-05 12:30:31','2026-08-05 13:38:42'),(134,4,'ACME001',NULL,'WEB','Menu Audit Report',NULL,'clock-history','menuauditreport','report/menu-audit-report.html','_SELF','New',NULL,10,1,1,NULL,'2026-08-05 14:19:05','2026-08-05 14:19:05'),(200,20,'ACME001','https://sfaexpert.com','WEB','Employee','Employee Master','person-workspace','employee','master/employee.html','_SELF','New',NULL,0,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:36'),(210,21,'ACME001','https://sfaexpert.com','WEB','Appearance','Appearance','palette','appearance','settings/appearance.html','_SELF','New',NULL,0,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:36'),(211,21,'ACME001','https://sfaexpert.com','WEB','Settings','Settings','gear','settings','settings/general.html','_SELF','New',NULL,1,1,1,'<b>Settings</b> holds company-wide configuration.<br/>Currently: <b>Date Format</b> — controls every date picker and report date column across the app.','2026-08-03 13:57:09','2026-08-05 13:38:36'),(212,21,'ACME001','https://sfaexpert.com','WEB','My Profile','My Profile','person-circle','profile','settings/profile.html','_SELF','New',NULL,2,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:36'),(400,4,'ACME001','https://sfaexpert.com','WEB','DCR Report','DCR Report','clipboard-data','dcrreport','report/dcr-report.html','_SELF','New',NULL,0,1,1,'<b>DCR Report</b> shows every Daily Call Report entry.<br/>Pick a <b>Division</b> first — the filter panel narrows Route &rarr; Area &rarr; Employee from there.<br/>Nepal clients show their Nepali (Bikram Sambat) date instead of the regular date.','2026-08-03 13:57:09','2026-08-05 13:38:36'),(410,NULL,'ACME001','https://sfaexpert.com','BOTH','Inventory',NULL,'boxes',NULL,NULL,'_SELF','New',NULL,4,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:36'),(411,NULL,'ACME001','https://sfaexpert.com','BOTH','Sales',NULL,'cart3',NULL,NULL,'_SELF','New',NULL,5,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:36'),(412,NULL,'ACME001','https://sfaexpert.com','BOTH','Requests',NULL,'clipboard-check',NULL,NULL,'_SELF','New',NULL,6,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:36'),(413,NULL,'ACME001','https://sfaexpert.com','WEB','Utilities',NULL,'tools',NULL,NULL,'_SELF','New',NULL,4,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:41'),(414,NULL,'ACME001','https://sfaexpert.com','WEB','Updations',NULL,'pencil-square',NULL,NULL,'_SELF','New',NULL,6,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:36'),(415,NULL,'ACME001','https://sfaexpert.com','BOTH','Location',NULL,'geo-alt',NULL,NULL,'_SELF','New',NULL,7,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:36'),(416,NULL,'ACME001','https://sfaexpert.com','BOTH','Mail',NULL,'envelope',NULL,NULL,'_SELF','New',NULL,8,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:36'),(417,NULL,'ACME001','https://sfaexpert.com','BOTH','AI',NULL,'robot','ai','ai/chat.html','_SELF','New',NULL,9,1,1,NULL,'2026-08-03 13:57:09','2026-09-08 21:43:33'),(500,2,'ACME001','https://sfaexpert.com','WEB','Master Entry',NULL,'pencil-square',NULL,NULL,'_SELF','New',NULL,3,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(501,2,'ACME001','https://sfaexpert.com','WEB','Feed Clients',NULL,'person-plus',NULL,NULL,'_SELF','New',NULL,4,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(502,2,'ACME001','https://sfaexpert.com','WEB','Mapping',NULL,'diagram-3',NULL,NULL,'_SELF','New',NULL,5,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(503,2,'ACME001','https://sfaexpert.com','WEB','Copy Data',NULL,'files',NULL,NULL,'_SELF','New',NULL,6,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(504,2,'ACME001','https://sfaexpert.com','WEB','Data Transfer',NULL,'arrow-left-right',NULL,NULL,'_SELF','New',NULL,7,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(505,2,'ACME001','https://sfaexpert.com','WEB','Expense',NULL,'cash-stack',NULL,NULL,'_SELF','New',NULL,8,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(506,2,'ACME001','https://sfaexpert.com','WEB','Sponsor Data',NULL,'briefcase',NULL,NULL,'_SELF','New',NULL,9,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(510,500,'ACME001','https://sfaexpert.com','WEB','Create Employee',NULL,'person-badge','createemployee','master/create-employee.html','_SELF','New',NULL,0,1,1,NULL,'2026-08-03 13:57:09','2026-10-07 15:41:54'),(511,500,'ACME001','https://sfaexpert.com','WEB','Create Designation',NULL,'person-workspace','designationmaster','master/designation-master.html','_SELF','New',NULL,1,1,1,NULL,'2026-08-03 13:57:09','2026-10-08 16:11:28'),(512,500,'ACME001','https://sfaexpert.com','WEB','Create District',NULL,'geo','hq','master/hq.html','_SELF','New',NULL,2,1,1,NULL,'2026-08-03 13:57:09','2026-10-08 16:18:30'),(513,500,'ACME001','https://sfaexpert.com','WEB','Create State',NULL,'signpost','state','master/state.html','_SELF','New',NULL,3,1,1,NULL,'2026-08-03 13:57:09','2026-10-08 16:18:30'),(514,500,'ACME001','https://sfaexpert.com','WEB','Create Promoitem',NULL,'megaphone',NULL,NULL,'_SELF','New',NULL,4,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(515,500,'ACME001','https://sfaexpert.com','WEB','Create Items',NULL,'box',NULL,NULL,'_SELF','New',NULL,5,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(516,500,'ACME001',NULL,'WEB','Menu Master',NULL,'diagram-3-fill','menumaster','utilities/menu-master.html','_SELF','New',NULL,6,1,1,NULL,'2026-08-05 14:19:05','2026-08-05 14:19:05'),(517,500,'ACME001',NULL,'WEB','Menu Copy',NULL,'diagram-2','menucopy','utilities/menu-copy.html','_SELF','New',NULL,7,1,1,NULL,'2026-08-05 14:30:17','2026-08-05 14:30:17'),(518,500,'ACME001',NULL,'WEB','Permission Master',NULL,'shield-lock','permissionmaster','utilities/permission-master.html','_SELF','New',NULL,8,1,1,NULL,'2026-10-08 13:25:13','2026-10-08 13:25:13'),(520,501,'ACME001','https://sfaexpert.com','WEB','Multi Client Add Single Area',NULL,'geo-alt',NULL,NULL,'_SELF','New',NULL,0,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(521,501,'ACME001','https://sfaexpert.com','WEB','Multi Client Add In Detail',NULL,'list-check',NULL,NULL,'_SELF','New',NULL,1,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(522,501,'ACME001','https://sfaexpert.com','WEB','Multi Client Add Multi Area',NULL,'geo-alt-fill',NULL,NULL,'_SELF','New',NULL,2,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(530,502,'ACME001','https://sfaexpert.com','WEB','Party Client Mapping',NULL,'link-45deg',NULL,NULL,'_SELF','New',NULL,0,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(531,502,'ACME001','https://sfaexpert.com','WEB','Party Client Mapping View',NULL,'eye',NULL,NULL,'_SELF','New',NULL,1,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(532,502,'ACME001','https://sfaexpert.com','WEB','Party Client Mapping Approve',NULL,'check2-circle',NULL,NULL,'_SELF','New',NULL,2,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(533,502,'ACME001','https://sfaexpert.com','WEB','Employee Retailer Mapping',NULL,'link-45deg',NULL,NULL,'_SELF','New',NULL,3,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(534,502,'ACME001','https://sfaexpert.com','WEB','Employee Retailer Mapping View',NULL,'eye',NULL,NULL,'_SELF','New',NULL,4,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(535,502,'ACME001','https://sfaexpert.com','WEB','CNF Creation',NULL,'plus-square',NULL,NULL,'_SELF','New',NULL,5,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(536,502,'ACME001','https://sfaexpert.com','WEB','CNF View',NULL,'eye',NULL,NULL,'_SELF','New',NULL,6,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(537,502,'ACME001','https://sfaexpert.com','WEB','CNF Primary',NULL,'star',NULL,NULL,'_SELF','New',NULL,7,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(538,502,'ACME001','https://sfaexpert.com','WEB','CNF Closing',NULL,'x-square',NULL,NULL,'_SELF','New',NULL,8,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(539,502,'ACME001','https://sfaexpert.com','WEB','CNF Party Mapping',NULL,'link-45deg',NULL,NULL,'_SELF','New',NULL,9,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(540,502,'ACME001','https://sfaexpert.com','WEB','Client Degree Mapping',NULL,'mortarboard',NULL,NULL,'_SELF','New',NULL,10,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(541,502,'ACME001','https://sfaexpert.com','WEB','Client Degree Mapping View',NULL,'eye',NULL,NULL,'_SELF','New',NULL,11,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(542,502,'ACME001','https://sfaexpert.com','WEB','Client Product Mapping',NULL,'link-45deg',NULL,NULL,'_SELF','New',NULL,12,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(543,502,'ACME001','https://sfaexpert.com','WEB','Area Route Mapping',NULL,'link-45deg',NULL,NULL,'_SELF','New',NULL,13,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(544,502,'ACME001','https://sfaexpert.com','WEB','Area Route Mapping View',NULL,'eye',NULL,NULL,'_SELF','New',NULL,14,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(550,503,'ACME001','https://sfaexpert.com','WEB','Copy Client to New Employee',NULL,'person-lines-fill',NULL,NULL,'_SELF','New',NULL,0,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(551,503,'ACME001','https://sfaexpert.com','WEB','Copy Party to New Employee',NULL,'person-lines-fill',NULL,NULL,'_SELF','New',NULL,1,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(560,504,'ACME001','https://sfaexpert.com','WEB','District Transfer',NULL,'arrow-left-right',NULL,NULL,'_SELF','New',NULL,0,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(561,504,'ACME001','https://sfaexpert.com','WEB','Transfer Standard Tour Plan',NULL,'signpost-split',NULL,NULL,'_SELF','New',NULL,1,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(562,504,'ACME001','https://sfaexpert.com','WEB','Transfer Data to New Employee',NULL,'arrow-right',NULL,NULL,'_SELF','New',NULL,2,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(563,504,'ACME001','https://sfaexpert.com','WEB','Transfer Clients to New Employee',NULL,'arrow-right',NULL,NULL,'_SELF','New',NULL,3,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(564,504,'ACME001','https://sfaexpert.com','WEB','Transfer Area to New Employee',NULL,'arrow-right',NULL,NULL,'_SELF','New',NULL,4,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(565,504,'ACME001','https://sfaexpert.com','WEB','Transfer Party to New Employee',NULL,'arrow-right',NULL,NULL,'_SELF','New',NULL,5,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(570,505,'ACME001','https://sfaexpert.com','WEB','Inputs',NULL,'input-cursor',NULL,NULL,'_SELF','New',NULL,0,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(571,505,'ACME001','https://sfaexpert.com','WEB','Sample',NULL,'box-seam',NULL,NULL,'_SELF','New',NULL,1,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(580,570,'ACME001','https://sfaexpert.com','WEB','Issue Samples - Employee',NULL,'person-check',NULL,NULL,'_SELF','New',NULL,0,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(581,570,'ACME001','https://sfaexpert.com','WEB','Issue Samples - State',NULL,'geo-alt',NULL,NULL,'_SELF','New',NULL,1,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(582,570,'ACME001','https://sfaexpert.com','WEB','Multi Employee Sample Issue',NULL,'people',NULL,NULL,'_SELF','New',NULL,2,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(590,571,'ACME001','https://sfaexpert.com','WEB','Issue Samples - Employee',NULL,'person-check',NULL,NULL,'_SELF','New',NULL,0,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(591,571,'ACME001','https://sfaexpert.com','WEB','Issue Samples - State',NULL,'geo-alt',NULL,NULL,'_SELF','New',NULL,1,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(592,571,'ACME001','https://sfaexpert.com','WEB','Multi Employee Sample Issue',NULL,'people',NULL,NULL,'_SELF','New',NULL,2,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(600,506,'ACME001','https://sfaexpert.com','WEB','Feed Investment',NULL,'cash-coin',NULL,NULL,'_SELF','New',NULL,0,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(601,506,'ACME001','https://sfaexpert.com','WEB','Update CRM Status',NULL,'arrow-repeat',NULL,NULL,'_SELF','New',NULL,1,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(602,506,'ACME001','https://sfaexpert.com','WEB','Feed Client Business',NULL,'graph-up',NULL,NULL,'_SELF','New',NULL,2,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(603,506,'ACME001','https://sfaexpert.com','WEB','Feed CRM Budget Yearly',NULL,'calendar4-range',NULL,NULL,'_SELF','New',NULL,3,1,1,NULL,'2026-08-03 13:57:09','2026-08-05 13:38:42'),(700,413,'ACME001','https://sfaexpert.com','WEB','Menu Visibility','Menu Visibility','eye','menu-visibility','utilities/menu-visibility.html','_BLANK','New',NULL,0,1,1,'Show or hide menu items per employee (or for everyone), and hide items for yourself.','2026-08-03 15:52:26','2026-08-05 13:38:36'),(701,413,'ACME001',NULL,'APP','Settings','Settings','settings','settings','','_SELF','New',NULL,0,1,1,'Moble App Menu settings','2026-08-03 15:52:26','2026-08-05 13:38:36'),(702,413,'ACME001',NULL,'APP','DCR Submit','Dcr Submit','dcr','dcr-submit','','_SELF','New',NULL,1,1,1,'Moble App Menu settings','2026-08-03 15:52:26','2026-08-05 13:38:36'),(703,413,'ACME001',NULL,'APP','Tour Plan','Tour Plan','tourplan','tour-plan','','_SELF','New',NULL,2,1,1,'Moble App Menu settings','2026-08-03 15:52:26','2026-08-05 13:38:36'),(704,12,'ACME001',NULL,'WEB','Brand','Brand Master','award','brandmaster','master/brand-master.html','_SELF','New',NULL,55,1,1,NULL,'2026-10-17 11:31:56','2026-10-17 11:31:56'),(705,12,'ACME001',NULL,'WEB','Item','Item Master','capsule','itemmaster','master/item-master.html','_SELF','New',NULL,56,1,1,NULL,'2026-10-17 12:43:02','2026-10-17 12:43:02'),(706,500,'ACME001',NULL,'WEB','Password Reset','User Password Reset','key','passwordreset','master/password-reset.html','_SELF','New',NULL,60,1,1,NULL,'2026-10-17 16:54:57','2026-10-17 16:54:57'),(707,12,'ACME001',NULL,'WEB','Create Multiple Sample','Create Multiple Sample From Item','collection','samplemulticreate','master/sample-multi-create.html','_SELF','New',NULL,57,1,1,NULL,'2026-10-17 16:55:12','2026-10-17 16:55:12'),(708,500,'ACME001',NULL,'WEB','Client Master','Client Master','hospital','clientmaster','master/client-master.html','_SELF','New',NULL,20,1,1,NULL,'2026-10-19 13:29:54','2026-10-19 13:29:54'),(709,500,'ACME001',NULL,'WEB','Salutation','Salutation Master','person-badge','salutationmaster','master/salutation-master.html','_SELF','New',NULL,21,1,1,NULL,'2026-10-19 14:02:11','2026-10-19 14:02:11'),(710,500,'ACME001',NULL,'WEB','Team Hierarchy','Team Hierarchy','diagram-3','teamhierarchy','master/team-hierarchy.html','_SELF','New',NULL,22,1,1,NULL,'2026-10-26 12:37:45','2026-10-26 12:37:45'),(711,4,'ACME001',NULL,'WEB','DCR','Daily Call Report','journal-check','dcrsubmit','dcr/dcr-submit.html','_SELF','New',NULL,10,1,1,NULL,'2026-11-09 13:14:00','2026-11-09 13:14:00'),(712,500,'ACME001',NULL,'WEB','DCR Tabs','DCR Tabs (who gets which tab)','ui-checks-grid','dcrworktype','master/dcr-worktype.html','_SELF','New',NULL,23,1,1,NULL,'2026-11-09 13:14:00','2026-11-09 13:14:00'),(713,500,'ACME001',NULL,'WEB','DCR Rules','DCR Rules (validations)','shield-check','dcrrules','master/dcr-rules.html','_SELF','New',NULL,24,1,1,NULL,'2026-11-09 14:24:20','2026-11-09 14:24:20'),(714,4,'ACME001',NULL,'WEB','Tour Plan','Tour Plan (month calendar, submit, approval)','calendar3','tourplan','tp/tour-plan.html','_SELF','New',NULL,6,1,1,NULL,'2026-11-09 20:16:16','2026-11-09 20:16:16'),(715,500,'ACME001',NULL,'WEB','Holiday Master','Holidays and weekly off','calendar-event','holidaymaster','master/holiday-master.html','_SELF','New',NULL,25,1,1,NULL,'2026-11-09 20:16:16','2026-11-09 20:16:16'),(716,500,'ACME001',NULL,'WEB','Marquee Message','Scrolling message in the header','megaphone','marqueemessage','master/marquee.html','_SELF','New',NULL,26,1,1,NULL,'2026-11-10 13:08:49','2026-11-10 13:08:49'),(717,500,'ACME001',NULL,'WEB','HR Setup','Company, branches, departments, grades','building','hrsetup','hr/hr-setup.html','_SELF','New',NULL,40,1,1,NULL,'2026-11-10 13:59:57','2026-11-10 13:59:57'),(718,500,'ACME001',NULL,'WEB','HR Settings','Effective-dated rules and rates','sliders','hrsettings','hr/hr-settings.html','_SELF','New',NULL,41,1,1,NULL,'2026-11-10 13:59:57','2026-11-10 13:59:57'),(719,500,'ACME001',NULL,'WEB','HR Roles & Access','Roles and permission matrix','shield-lock','hrroles','hr/hr-roles.html','_SELF','New',NULL,42,1,1,NULL,'2026-11-10 13:59:57','2026-11-10 13:59:57'),(720,500,'ACME001',NULL,'WEB','HR Audit Log','Who changed what','journal-text','hraudit','hr/hr-audit.html','_SELF','New',NULL,43,1,1,NULL,'2026-11-10 13:59:57','2026-11-10 13:59:57'),(721,500,'ACME001',NULL,'WEB','Leave Master','Leave types and policy','calendar2-x','hrleavemaster','hr/leave-master.html','_SELF','New',NULL,44,1,1,NULL,'2026-11-10 14:30:56','2026-11-10 14:30:56'),(722,4,'ACME001',NULL,'WEB','My Leave','Balance, apply, approvals','calendar-check','myleave','hr/leave-my.html','_SELF','New',NULL,9,1,1,NULL,'2026-11-10 14:30:56','2026-11-10 14:34:40'),(723,500,'ACME001',NULL,'WEB','Salary Head Master','Earnings and deductions','cash-coin','salaryhead','hr/salary-head.html','_SELF','New',NULL,46,1,1,NULL,'2026-11-10 15:05:20','2026-11-10 15:05:20'),(724,500,'ACME001',NULL,'WEB','Employee Salary','Salary of each employee','person-vcard','empsalary','hr/emp-salary.html','_SELF','New',NULL,47,1,1,NULL,'2026-11-10 15:05:20','2026-11-10 15:05:20'),(725,500,'ACME001',NULL,'WEB','Payroll','Generate, hold, approve salary','wallet2','payroll','hr/payroll.html','_SELF','New',NULL,48,1,1,NULL,'2026-11-10 15:05:20','2026-11-10 15:05:20'),(726,500,'ACME001',NULL,'WEB','Salary Hold','Hold salary state / HQ / designation / employee wise','pause-circle','salaryhold','hr/salary-hold.html','_SELF','New',NULL,49,1,1,NULL,'2026-11-10 15:05:20','2026-11-10 15:05:20'),(727,500,'ACME001',NULL,'WEB','Salary Slip Design','What the slip shows, logo, notes','file-earmark-text','slipdesign','hr/slip-design.html','_SELF','New',NULL,50,1,1,NULL,'2026-11-10 15:05:20','2026-11-10 15:05:20'),(728,4,'ACME001',NULL,'WEB','My Salary Slip','My payslips','receipt','mypayslip','hr/my-payslip.html','_SELF','New',NULL,10,1,1,NULL,'2026-11-10 15:05:20','2026-11-10 15:05:20'),(729,500,'ACME001',NULL,'WEB','Mark Attendance / Leave','Mark attendance or leave for several employees','calendar2-check','markattendance','hr/mark-attendance.html','_SELF','New',NULL,51,1,1,NULL,'2026-11-10 16:18:08','2026-11-10 16:18:08'),(730,500,'ACME001',NULL,'WEB','Client Retag Approval','Approve client location (re)tag requests','geo-alt','clientretag','master/client-retag.html','_SELF','New',NULL,52,1,1,NULL,'2026-11-11 11:35:52','2026-11-11 11:35:52'),(731,4,'ACME001',NULL,'WEB','Attendance Report','Employee attendance sheet of a month / period','calendar-check','attendancereport','report/attendance-report.html','_SELF','New',NULL,9,1,1,NULL,'2026-11-11 16:54:24','2026-11-11 16:54:24'),(732,500,'ACME001',NULL,'WEB','Attendance Rules','Calls / hours conditions for the attendance report','rulers','attendancerules','master/attendance-rules.html','_SELF','New',NULL,53,1,1,NULL,'2026-11-11 16:54:24','2026-11-11 16:54:24'),(733,4,'ACME001',NULL,'WEB','Calendar Report','Month calendar: state / HQ / designation / employee wise','calendar3','calendarreport','report/calendar-report.html','_SELF','New',NULL,10,1,1,NULL,'2026-11-11 17:17:31','2026-11-11 17:17:31'),(734,500,'ACME001',NULL,'WEB','DCR Permissions','Back-date submit and DCR edit permissions','unlock','dcrpermission','master/dcr-permission.html','_SELF','New',NULL,54,1,1,NULL,'2026-11-11 17:23:31','2026-11-11 17:23:31');

/*Table structure for table `company_profile` */

DROP TABLE IF EXISTS `company_profile`;

CREATE TABLE `company_profile` (
  `id` int NOT NULL,
  `company_name` varchar(160) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `website` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `logo` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `updated_at` datetime DEFAULT NULL,
  `updated_by` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `company_profile` */

insert  into `company_profile`(`id`,`company_name`,`address`,`city`,`phone`,`email`,`website`,`logo`,`updated_at`,`updated_by`) values (1,'Acme Pharma','B-56 Surya vihar','Gurugram','122006','optcrm@gmail.com','https://optcrm.com','data:image/png;base64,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','2026-07-30 11:07:40','acme');

/*Table structure for table `company_setting_master` */

DROP TABLE IF EXISTS `company_setting_master`;

CREATE TABLE `company_setting_master` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `setting_key` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `setting_value` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `updated_by` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_app_setting_key` (`setting_key`)
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `company_setting_master` */

insert  into `company_setting_master`(`oid`,`setting_key`,`setting_value`,`updated_at`,`updated_by`) values (1,'dateFormat','dd-MM-yyyy','2026-07-31 08:52:40','acme'),(3,'contentProtection','N','2026-07-31 10:03:34','acme'),(10,'theme.mode','light','2026-08-01 17:05:05','acme'),(11,'theme.navLayout','horizontal','2026-08-03 10:32:58','acme'),(12,'loader.image','loader-e8220c4d0d674e7db81ab8195e7b6b01.png','2026-09-08 07:29:15','acme'),(13,'loader.type','image','2026-09-08 07:29:15','acme'),(14,'loader.anim','spin','2026-09-08 07:29:15','acme'),(15,'loader.size','56','2026-09-08 07:29:15','acme'),(16,'loader.speed','800','2026-09-08 07:29:15','acme'),(17,'loader.text','Loading.......','2026-09-08 07:29:15','acme'),(18,'loader.round','true','2026-09-08 07:29:15','acme'),(19,'loader.ring','true','2026-09-08 07:29:15','acme'),(20,'loader.bar','true','2026-09-08 07:29:15','acme'),(21,'empcode.prefix','AWT','2026-09-08 14:28:00','system'),(22,'empcode.width','0','2026-09-08 14:28:00','system'),(23,'empcode.suffix','','2026-09-08 14:28:00','system');

/*Table structure for table `country_master` */

DROP TABLE IF EXISTS `country_master`;

CREATE TABLE `country_master` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `country_code` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `country_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_country_code` (`country_code`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `country_master` */

insert  into `country_master`(`oid`,`country_code`,`country_name`,`status`) values (1,'IN','India',1),(2,'NP','Nepal',1);

/*Table structure for table `dcr_area_summary` */

DROP TABLE IF EXISTS `dcr_area_summary`;

CREATE TABLE `dcr_area_summary` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `dcr_id` bigint unsigned NOT NULL,
  `emp_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `dcr_date` date NOT NULL COMMENT 'copy of the parent: who worked in an area on which day, without a join',
  `area_id` bigint NOT NULL,
  `area_role` varchar(10) NOT NULL COMMENT 'START / VISITED / END / STAY',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_dcr_area` (`dcr_id`,`area_id`,`area_role`),
  KEY `ix_dcr_area_area` (`area_id`,`dcr_date`),
  KEY `ix_dcr_area_emp` (`emp_id`,`dcr_date`),
  CONSTRAINT `fk_dca_area` FOREIGN KEY (`area_id`) REFERENCES `area_master` (`oid`),
  CONSTRAINT `fk_dca_dcr` FOREIGN KEY (`dcr_id`) REFERENCES `dcr_parent_summary` (`dcr_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `dcr_area_summary` */

insert  into `dcr_area_summary`(`id`,`dcr_id`,`emp_id`,`dcr_date`,`area_id`,`area_role`) values (16,3,'ACM205','2026-11-09',11,'START'),(17,3,'ACM205','2026-11-09',1,'VISITED'),(18,3,'ACM205','2026-11-09',11,'VISITED'),(27,148,'ACM205','2026-11-11',10,'START'),(28,148,'ACM205','2026-11-11',1,'VISITED'),(32,149,'ACM205','2026-11-13',13,'START'),(33,149,'ACM205','2026-11-13',1,'VISITED');

/*Table structure for table `dcr_client_sample` */

DROP TABLE IF EXISTS `dcr_client_sample`;

CREATE TABLE `dcr_client_sample` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `dcr_id` bigint unsigned NOT NULL,
  `client_kind` tinyint NOT NULL COMMENT '1 listed, 2 unlisted',
  `client_ref_id` bigint unsigned NOT NULL COMMENT 'client_master.id or dcr_unlisted_client_summary.id',
  `item_id` bigint unsigned NOT NULL COMMENT '-> item_master.id',
  `item_type` varchar(20) NOT NULL COMMENT 'PRODUCT / SAMPLE / GIFT / INPUT (as on the item)',
  `qty` int unsigned NOT NULL DEFAULT '0',
  `pob_qty` int unsigned NOT NULL DEFAULT '0',
  `rate` decimal(12,2) NOT NULL DEFAULT '0.00',
  `amount` decimal(14,2) NOT NULL DEFAULT '0.00',
  `is_detailed` tinyint(1) NOT NULL DEFAULT '0',
  `remarks` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_dcr_sample` (`dcr_id`,`client_kind`,`client_ref_id`,`item_id`,`item_type`),
  KEY `ix_dcr_sample_item` (`item_id`,`dcr_id`),
  CONSTRAINT `fk_dsm_dcr` FOREIGN KEY (`dcr_id`) REFERENCES `dcr_parent_summary` (`dcr_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_dsm_item` FOREIGN KEY (`item_id`) REFERENCES `item_master` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `dcr_client_sample` */

insert  into `dcr_client_sample`(`id`,`dcr_id`,`client_kind`,`client_ref_id`,`item_id`,`item_type`,`qty`,`pob_qty`,`rate`,`amount`,`is_detailed`,`remarks`) values (11,3,1,21,1,'PRODUCT',0,0,'0.00','0.00',1,NULL),(12,3,1,21,2,'SAMPLE',1,0,'100.00','0.00',0,NULL),(13,3,1,33,1,'PRODUCT',0,4,'0.00','0.00',1,NULL),(14,3,1,33,2,'SAMPLE',4,0,'100.00','0.00',0,NULL),(17,149,1,21,1,'PRODUCT',0,2,'0.00','0.00',1,NULL),(18,149,1,21,2,'SAMPLE',2,0,'100.00','0.00',0,NULL);

/*Table structure for table `dcr_client_summary` */

DROP TABLE IF EXISTS `dcr_client_summary`;

CREATE TABLE `dcr_client_summary` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `dcr_id` bigint unsigned NOT NULL,
  `emp_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'copy of the parent, for per-employee queries',
  `client_id` bigint NOT NULL COMMENT '-> client_master.id',
  `worktype_code` varchar(30) NOT NULL DEFAULT 'CLIENT' COMMENT 'the tab it was entered under',
  `visit_type` varchar(30) NOT NULL DEFAULT 'CALL',
  `activity_type` varchar(60) DEFAULT NULL,
  `area_id` bigint DEFAULT NULL,
  `in_time` time DEFAULT NULL,
  `out_time` time DEFAULT NULL,
  `checkin_at` datetime DEFAULT NULL,
  `checkin_lat` decimal(10,7) DEFAULT NULL,
  `checkin_lng` decimal(10,7) DEFAULT NULL,
  `pob_value` decimal(12,2) NOT NULL DEFAULT '0.00',
  `remarks` text,
  `is_refused` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'client refused to meet',
  `next_visit` date DEFAULT NULL,
  `next_visit_priority` varchar(20) DEFAULT NULL,
  `next_visit_remarks` varchar(200) DEFAULT NULL,
  `signature_path` varchar(255) DEFAULT NULL,
  `checkin_address` varchar(500) DEFAULT NULL,
  `checkin_distance_m` int DEFAULT NULL COMMENT 'metres from the tagged client location at check-in',
  `checkout_lat` decimal(10,7) DEFAULT NULL,
  `checkout_lng` decimal(10,7) DEFAULT NULL,
  `checkout_address` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_dcr_client` (`dcr_id`,`client_id`,`visit_type`),
  KEY `ix_dcr_client_client` (`client_id`,`dcr_id`),
  KEY `ix_dcr_client_emp` (`emp_id`,`dcr_id`),
  KEY `fk_dcs_area` (`area_id`),
  CONSTRAINT `fk_dcs_area` FOREIGN KEY (`area_id`) REFERENCES `area_master` (`oid`),
  CONSTRAINT `fk_dcs_client` FOREIGN KEY (`client_id`) REFERENCES `client_master` (`id`),
  CONSTRAINT `fk_dcs_dcr` FOREIGN KEY (`dcr_id`) REFERENCES `dcr_parent_summary` (`dcr_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `dcr_client_summary` */

insert  into `dcr_client_summary`(`id`,`dcr_id`,`emp_id`,`client_id`,`worktype_code`,`visit_type`,`activity_type`,`area_id`,`in_time`,`out_time`,`checkin_at`,`checkin_lat`,`checkin_lng`,`pob_value`,`remarks`,`is_refused`,`next_visit`,`next_visit_priority`,`next_visit_remarks`,`signature_path`,`checkin_address`,`checkin_distance_m`,`checkout_lat`,`checkout_lng`,`checkout_address`) values (8,3,'ACM205',21,'CLIENT','Visit','CME',1,'15:36:00','15:38:00','2026-11-08 06:36:00','25.5108421','86.5705374','0.00',NULL,0,NULL,'MEDIUM',NULL,NULL,NULL,NULL,NULL,NULL,NULL),(9,3,'ACM205',33,'RETAILER','Visit','CME',11,'18:05:00','18:08:00','2026-11-09 01:35:00','25.5108117','86.5704603','0.00','sdfsdfsd',0,'2026-11-09','MEDIUM','dsdfs','dcr/247c9555cd0648d28b29f9a9bffcb2c6.png',NULL,NULL,NULL,NULL,NULL),(13,148,'ACM205',21,'CLIENT','Visit',NULL,1,'11:52:00','11:52:00','2026-11-11 00:52:00','25.5108421','86.5705374','0.00',NULL,0,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL),(15,149,'ACM205',21,'CLIENT','Visit',NULL,1,'12:48:00','12:49:00','2026-11-13 01:48:00','25.5108421','86.5705374','0.00',NULL,0,NULL,NULL,NULL,NULL,NULL,0,'25.5108421','86.5705374',NULL);

/*Table structure for table `dcr_client_treatment` */

DROP TABLE IF EXISTS `dcr_client_treatment`;

CREATE TABLE `dcr_client_treatment` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `dcr_id` bigint unsigned NOT NULL,
  `client_kind` tinyint NOT NULL COMMENT '1 listed, 2 unlisted',
  `client_ref_id` bigint unsigned NOT NULL,
  `treatment_id` int unsigned NOT NULL COMMENT '-> treatment_master.id',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_dcr_treatment` (`dcr_id`,`client_kind`,`client_ref_id`,`treatment_id`),
  KEY `ix_dcr_treatment_t` (`treatment_id`),
  CONSTRAINT `fk_dct_dcr` FOREIGN KEY (`dcr_id`) REFERENCES `dcr_parent_summary` (`dcr_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_dct_t` FOREIGN KEY (`treatment_id`) REFERENCES `treatment_master` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `dcr_client_treatment` */

/*Table structure for table `dcr_date_permission` */

DROP TABLE IF EXISTS `dcr_date_permission`;

CREATE TABLE `dcr_date_permission` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(40) NOT NULL,
  `perm_type` varchar(10) NOT NULL COMMENT 'BACKDATE = may fill the DCR of dcr_from..dcr_to although it is past the lock period; EDIT = may change an already submitted DCR of dcr_from..dcr_to',
  `dcr_from` date NOT NULL,
  `dcr_to` date NOT NULL COMMENT 'the DCR dates the permission covers',
  `allow_from` date NOT NULL,
  `allow_to` date NOT NULL COMMENT 'the days on which the employee may use it; after allow_to it is expired and not listed',
  `reason` varchar(255) NOT NULL,
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_dcrperm_emp` (`emp_id`,`perm_type`,`allow_to`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='per employee back-date submit / DCR edit permissions with a validity window';

/*Data for the table `dcr_date_permission` */

/*Table structure for table `dcr_expense` */

DROP TABLE IF EXISTS `dcr_expense`;

CREATE TABLE `dcr_expense` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `dcr_id` bigint unsigned NOT NULL,
  `expense_id` int unsigned NOT NULL COMMENT '-> expense_master.id',
  `amount` decimal(12,2) NOT NULL,
  `description` varchar(150) DEFAULT NULL,
  `client_kind` tinyint NOT NULL DEFAULT '0' COMMENT '0 none, 1 listed, 2 unlisted (e.g. a gift to a client)',
  `client_ref_id` bigint unsigned NOT NULL DEFAULT '0',
  `from_area_id` bigint DEFAULT NULL COMMENT 'travel only',
  `to_area_id` bigint DEFAULT NULL,
  `start_km` decimal(9,1) DEFAULT NULL,
  `end_km` decimal(9,1) DEFAULT NULL,
  `total_km` decimal(9,1) GENERATED ALWAYS AS (if(((`start_km` is null) or (`end_km` is null)),NULL,(`end_km` - `start_km`))) VIRTUAL,
  `start_image_path` varchar(255) DEFAULT NULL COMMENT 'odometer photo (a stored file, not base64)',
  `end_image_path` varchar(255) DEFAULT NULL,
  `file_name` varchar(255) DEFAULT NULL COMMENT 'bill / receipt',
  `file_type` varchar(100) DEFAULT NULL,
  `file_path` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_dcr_expense_dcr` (`dcr_id`),
  KEY `ix_dcr_expense_type` (`expense_id`,`dcr_id`),
  KEY `fk_dex_from` (`from_area_id`),
  KEY `fk_dex_to` (`to_area_id`),
  CONSTRAINT `fk_dex_dcr` FOREIGN KEY (`dcr_id`) REFERENCES `dcr_parent_summary` (`dcr_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_dex_from` FOREIGN KEY (`from_area_id`) REFERENCES `area_master` (`oid`),
  CONSTRAINT `fk_dex_to` FOREIGN KEY (`to_area_id`) REFERENCES `area_master` (`oid`),
  CONSTRAINT `fk_dex_type` FOREIGN KEY (`expense_id`) REFERENCES `expense_master` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `dcr_expense` */

/*Table structure for table `dcr_leaflets_summary` */

DROP TABLE IF EXISTS `dcr_leaflets_summary`;

CREATE TABLE `dcr_leaflets_summary` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `dcr_id` bigint unsigned NOT NULL,
  `client_kind` tinyint NOT NULL COMMENT '1 listed, 2 unlisted',
  `client_ref_id` bigint unsigned NOT NULL,
  `item_id` bigint unsigned NOT NULL COMMENT '-> item_master.id (the leaflet)',
  `qty` int unsigned NOT NULL DEFAULT '0',
  `value` decimal(12,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_dcr_leaflet` (`dcr_id`,`client_kind`,`client_ref_id`,`item_id`),
  KEY `ix_dcr_leaflet_item` (`item_id`),
  CONSTRAINT `fk_dlf_dcr` FOREIGN KEY (`dcr_id`) REFERENCES `dcr_parent_summary` (`dcr_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_dlf_item` FOREIGN KEY (`item_id`) REFERENCES `item_master` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `dcr_leaflets_summary` */

/*Table structure for table `dcr_parent_summary` */

DROP TABLE IF EXISTS `dcr_parent_summary`;

CREATE TABLE `dcr_parent_summary` (
  `dcr_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `dcr_date` date NOT NULL,
  `work_type` varchar(20) NOT NULL DEFAULT 'WORKING' COMMENT 'WORKING / LEAVE / HOLIDAY / MEETING / TRAINING',
  `designation_id` int DEFAULT NULL COMMENT 'designation on that day (promotion-proof)',
  `manager_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT 'immediate manager on that day',
  `start_area_id` bigint DEFAULT NULL COMMENT 'where the day started',
  `start_area_type` varchar(30) DEFAULT NULL COMMENT 'area_master.area_type (HQ / EX / OUT ...) of the start area, copied when the day starts',
  `working_area_id` bigint DEFAULT NULL,
  `time_in` time DEFAULT NULL,
  `time_out` time DEFAULT NULL,
  `travel_mode` varchar(30) DEFAULT NULL,
  `meter_start` decimal(9,1) DEFAULT NULL,
  `meter_end` decimal(9,1) DEFAULT NULL,
  `remarks` text,
  `day_end_area_id` bigint DEFAULT NULL,
  `day_end_at` datetime DEFAULT NULL,
  `day_end_remarks` varchar(200) DEFAULT NULL,
  `stay_area_id` bigint DEFAULT NULL,
  `stay_hotel` varchar(100) DEFAULT NULL,
  `listed_calls` smallint unsigned NOT NULL DEFAULT '0' COMMENT 'kept in step on save: fast lists, no counting',
  `unlisted_calls` smallint unsigned NOT NULL DEFAULT '0',
  `pob_total` decimal(12,2) NOT NULL DEFAULT '0.00',
  `expense_total` decimal(12,2) NOT NULL DEFAULT '0.00',
  `status` tinyint NOT NULL DEFAULT '0' COMMENT '0 draft, 1 submitted, 2 approved, 3 rejected',
  `submitted_at` datetime DEFAULT NULL,
  `submitted_through` tinyint NOT NULL DEFAULT '2' COMMENT '1 app, 2 web',
  `approved_by` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `approved_at` datetime DEFAULT NULL,
  `approval_remarks` varchar(150) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `start_lat` decimal(10,7) DEFAULT NULL,
  `start_lng` decimal(10,7) DEFAULT NULL,
  `start_address` varchar(500) DEFAULT NULL,
  `day_end_lat` decimal(10,7) DEFAULT NULL,
  `day_end_lng` decimal(10,7) DEFAULT NULL,
  `day_end_address` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`dcr_id`),
  UNIQUE KEY `uq_dcr_emp_date` (`emp_id`,`dcr_date`),
  KEY `ix_dcr_date` (`dcr_date`),
  KEY `ix_dcr_manager_date` (`manager_id`,`dcr_date`),
  KEY `ix_dcr_status_date` (`status`,`dcr_date`),
  KEY `fk_dcr_des` (`designation_id`),
  KEY `fk_dcr_area_start` (`start_area_id`),
  KEY `fk_dcr_area_work` (`working_area_id`),
  KEY `fk_dcr_area_end` (`day_end_area_id`),
  KEY `fk_dcr_area_stay` (`stay_area_id`),
  CONSTRAINT `fk_dcr_area_end` FOREIGN KEY (`day_end_area_id`) REFERENCES `area_master` (`oid`),
  CONSTRAINT `fk_dcr_area_start` FOREIGN KEY (`start_area_id`) REFERENCES `area_master` (`oid`),
  CONSTRAINT `fk_dcr_area_stay` FOREIGN KEY (`stay_area_id`) REFERENCES `area_master` (`oid`),
  CONSTRAINT `fk_dcr_area_work` FOREIGN KEY (`working_area_id`) REFERENCES `area_master` (`oid`),
  CONSTRAINT `fk_dcr_des` FOREIGN KEY (`designation_id`) REFERENCES `designation_master` (`id`),
  CONSTRAINT `fk_dcr_emp` FOREIGN KEY (`emp_id`) REFERENCES `emp_detail` (`emp_id`),
  CONSTRAINT `fk_dcr_mgr` FOREIGN KEY (`manager_id`) REFERENCES `emp_detail` (`emp_id`)
) ENGINE=InnoDB AUTO_INCREMENT=150 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `dcr_parent_summary` */

insert  into `dcr_parent_summary`(`dcr_id`,`emp_id`,`dcr_date`,`work_type`,`designation_id`,`manager_id`,`start_area_id`,`start_area_type`,`working_area_id`,`time_in`,`time_out`,`travel_mode`,`meter_start`,`meter_end`,`remarks`,`day_end_area_id`,`day_end_at`,`day_end_remarks`,`stay_area_id`,`stay_hotel`,`listed_calls`,`unlisted_calls`,`pob_total`,`expense_total`,`status`,`submitted_at`,`submitted_through`,`approved_by`,`approved_at`,`approval_remarks`,`created_at`,`updated_at`,`start_lat`,`start_lng`,`start_address`,`day_end_lat`,`day_end_lng`,`day_end_address`) values (3,'ACM205','2026-11-09','WORKING',NULL,'ACM208',11,NULL,NULL,'15:32:00',NULL,'Bus',NULL,NULL,'dasdasdas',NULL,NULL,NULL,NULL,NULL,2,0,'0.00','0.00',0,NULL,2,NULL,NULL,NULL,'2026-11-09 15:32:06','2026-11-09 18:05:03',NULL,NULL,NULL,NULL,NULL,NULL),(5,'ACME001','2026-11-10','LEAVE',13,NULL,NULL,NULL,NULL,'14:41:00',NULL,NULL,NULL,NULL,'due to testing',NULL,NULL,NULL,NULL,NULL,0,0,'0.00','0.00',0,NULL,2,NULL,NULL,NULL,'2026-11-10 14:41:02','2026-11-10 14:41:02',NULL,NULL,NULL,NULL,NULL,NULL),(6,'ACM205','2026-11-10','LEAVE',NULL,'ACM208',NULL,NULL,NULL,'14:42:00',NULL,NULL,NULL,NULL,'Testing',NULL,NULL,NULL,NULL,NULL,0,0,'0.00','0.00',0,NULL,2,NULL,NULL,NULL,'2026-11-10 14:42:24','2026-11-10 14:42:24',NULL,NULL,NULL,NULL,NULL,NULL),(148,'ACM205','2026-11-11','WORKING',NULL,'ACM208',10,'Urban',NULL,'11:51:00',NULL,'Bus',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,0,'0.00','0.00',0,NULL,2,NULL,NULL,NULL,'2026-11-11 11:51:04','2026-11-11 11:52:15','25.5108117','86.5704603',NULL,NULL,NULL,NULL),(149,'ACM205','2026-11-13','WORKING',NULL,'ACM208',13,'Urban',NULL,'12:48:00',NULL,'Bus',NULL,NULL,'45',NULL,NULL,NULL,NULL,NULL,1,0,'0.00','0.00',0,NULL,2,NULL,NULL,NULL,'2026-11-13 12:48:35','2026-11-13 12:49:00','25.5108421','86.5705374',NULL,NULL,NULL,NULL);

/*Table structure for table `dcr_sm_visits` */

DROP TABLE IF EXISTS `dcr_sm_visits`;

CREATE TABLE `dcr_sm_visits` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `dcr_id` bigint unsigned NOT NULL,
  `with_emp_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'who worked together with the DCR owner',
  `with_designation_id` int DEFAULT NULL COMMENT 'his designation on that day',
  `client_kind` tinyint NOT NULL DEFAULT '0' COMMENT '0 = the whole day, 1 listed, 2 unlisted',
  `client_ref_id` bigint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_dcr_joint` (`dcr_id`,`with_emp_id`,`client_kind`,`client_ref_id`),
  KEY `ix_dcr_joint_with` (`with_emp_id`,`dcr_id`),
  KEY `fk_dsv_des` (`with_designation_id`),
  CONSTRAINT `fk_dsv_dcr` FOREIGN KEY (`dcr_id`) REFERENCES `dcr_parent_summary` (`dcr_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_dsv_des` FOREIGN KEY (`with_designation_id`) REFERENCES `designation_master` (`id`),
  CONSTRAINT `fk_dsv_emp` FOREIGN KEY (`with_emp_id`) REFERENCES `emp_detail` (`emp_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `dcr_sm_visits` */

insert  into `dcr_sm_visits`(`id`,`dcr_id`,`with_emp_id`,`with_designation_id`,`client_kind`,`client_ref_id`) values (2,3,'ACM208',3,1,33),(4,149,'ACM208',3,1,21);

/*Table structure for table `dcr_unlisted_client_summary` */

DROP TABLE IF EXISTS `dcr_unlisted_client_summary`;

CREATE TABLE `dcr_unlisted_client_summary` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `dcr_id` bigint unsigned NOT NULL,
  `emp_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `worktype_code` varchar(30) NOT NULL DEFAULT 'UNLISTED',
  `client_name` varchar(120) NOT NULL,
  `client_type_id` bigint DEFAULT NULL,
  `speciality_id` bigint DEFAULT NULL,
  `category_id` bigint DEFAULT NULL,
  `qualification` varchar(100) DEFAULT NULL,
  `mobile` varchar(15) NOT NULL DEFAULT '',
  `contact_person` varchar(100) DEFAULT NULL,
  `address` varchar(300) DEFAULT NULL,
  `area_id` bigint DEFAULT NULL,
  `visit_type` varchar(30) NOT NULL DEFAULT 'CALL',
  `activity_type` varchar(60) DEFAULT NULL,
  `in_time` time DEFAULT NULL,
  `out_time` time DEFAULT NULL,
  `checkin_at` datetime DEFAULT NULL,
  `checkin_lat` decimal(10,7) DEFAULT NULL,
  `checkin_lng` decimal(10,7) DEFAULT NULL,
  `pob_value` decimal(12,2) NOT NULL DEFAULT '0.00',
  `remarks` text,
  `is_refused` tinyint(1) NOT NULL DEFAULT '0',
  `next_visit` date DEFAULT NULL,
  `next_visit_priority` varchar(20) DEFAULT NULL,
  `next_visit_remarks` varchar(200) DEFAULT NULL,
  `signature_path` varchar(255) DEFAULT NULL,
  `approval_status` tinyint NOT NULL DEFAULT '0' COMMENT '0 pending, 1 added to client master, 2 rejected',
  `approved_by` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `approved_at` datetime DEFAULT NULL,
  `checkin_address` varchar(500) DEFAULT NULL,
  `checkout_lat` decimal(10,7) DEFAULT NULL,
  `checkout_lng` decimal(10,7) DEFAULT NULL,
  `checkout_address` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_dcr_unlisted` (`dcr_id`,`client_name`,`mobile`),
  KEY `ix_dcr_unlisted_emp` (`emp_id`,`dcr_id`),
  KEY `ix_dcr_unlisted_approval` (`approval_status`),
  KEY `fk_dcu_ctype` (`client_type_id`),
  KEY `fk_dcu_spec` (`speciality_id`),
  KEY `fk_dcu_cat` (`category_id`),
  KEY `fk_dcu_area` (`area_id`),
  CONSTRAINT `fk_dcu_area` FOREIGN KEY (`area_id`) REFERENCES `area_master` (`oid`),
  CONSTRAINT `fk_dcu_cat` FOREIGN KEY (`category_id`) REFERENCES `category_master` (`oid`),
  CONSTRAINT `fk_dcu_ctype` FOREIGN KEY (`client_type_id`) REFERENCES `client_type` (`oid`),
  CONSTRAINT `fk_dcu_dcr` FOREIGN KEY (`dcr_id`) REFERENCES `dcr_parent_summary` (`dcr_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_dcu_spec` FOREIGN KEY (`speciality_id`) REFERENCES `speciality_master` (`oid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `dcr_unlisted_client_summary` */

/*Table structure for table `degree_master` */

DROP TABLE IF EXISTS `degree_master`;

CREATE TABLE `degree_master` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `degree_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `degree_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `short_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `display_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_degree_code` (`degree_code`),
  UNIQUE KEY `uk_degree_name` (`degree_name`),
  KEY `idx_active` (`is_active`),
  KEY `idx_display_order` (`display_order`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `degree_master` */

insert  into `degree_master`(`id`,`degree_code`,`degree_name`,`short_name`,`description`,`display_order`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,'MBBS','Bachelor of Medicine and Bachelor of Surgery','MBBS','Bachelor of Medicine and Bachelor of Surgery',1,1,'acme','2026-08-04 12:32:59','acme','2026-08-04 12:32:59');

/*Table structure for table `designation_master` */

DROP TABLE IF EXISTS `designation_master`;

CREATE TABLE `designation_master` (
  `id` int NOT NULL AUTO_INCREMENT,
  `designation` varchar(50) NOT NULL,
  `hierarchy_level` int NOT NULL,
  `display_order` int DEFAULT NULL,
  `grade` varchar(20) DEFAULT NULL,
  `designation_category` varchar(30) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `hierarchy_level` (`hierarchy_level`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `designation_master` */

insert  into `designation_master`(`id`,`designation`,`hierarchy_level`,`display_order`,`grade`,`designation_category`,`is_active`,`created_at`) values (1,'MR',10,1,NULL,'Field',1,'2026-10-19 16:33:46'),(2,'Sr MR',15,2,NULL,'Field',1,'2026-10-19 16:33:46'),(3,'ABM',20,3,NULL,'Manager',1,'2026-10-19 16:33:46'),(4,'Sr ABM',25,4,NULL,'Manager',1,'2026-10-19 16:33:46'),(5,'RSM',30,5,NULL,'Manager',1,'2026-10-19 16:33:46'),(6,'Sr RSM',35,6,NULL,'Manager',1,'2026-10-19 16:33:46'),(7,'ZSM',40,7,NULL,'Manager',1,'2026-10-19 16:33:46'),(8,'Sr ZSM',45,8,NULL,'Manager',1,'2026-10-19 16:33:46'),(9,'Sales Head',60,9,NULL,'Leadership',1,'2026-10-19 16:33:46'),(10,'Analyst',70,10,NULL,'Support',1,'2026-10-19 16:33:46'),(11,'HR',75,11,NULL,'Support',1,'2026-10-19 16:33:46'),(12,'Admin',90,12,NULL,'System',1,'2026-10-19 16:33:46'),(13,'Super Admin',100,13,NULL,'System',1,'2026-10-19 16:33:46');

/*Table structure for table `district` */

DROP TABLE IF EXISTS `district`;

CREATE TABLE `district` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `district_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `district_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `state_oid` bigint DEFAULT NULL,
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Y',
  PRIMARY KEY (`oid`),
  UNIQUE KEY `district_code` (`district_code`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `district` */

insert  into `district`(`oid`,`district_code`,`district_name`,`state_oid`,`status`) values (1,'DIST-AHM','Ahmedabad',1,'Y'),(2,'DIST-SUR','Surat',1,'Y');

/*Table structure for table `division_master` */

DROP TABLE IF EXISTS `division_master`;

CREATE TABLE `division_master` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `division_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `division_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Y',
  `created_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_division_code` (`division_code`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `division_master` */

insert  into `division_master`(`oid`,`division_code`,`division_name`,`status`,`created_on`) values (1,'DIV-GEN','General Division','Y','2026-07-18 20:41:43'),(2,'DIV-ONCO','Onco Division','Y','2026-07-18 20:41:43');

/*Table structure for table `document_master` */

DROP TABLE IF EXISTS `document_master`;

CREATE TABLE `document_master` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `document_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `document_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `short_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `display_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_document_code` (`document_code`),
  UNIQUE KEY `uk_document_name` (`document_name`),
  KEY `idx_active` (`is_active`),
  KEY `idx_display_order` (`display_order`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `document_master` */

insert  into `document_master`(`id`,`document_code`,`document_name`,`short_name`,`description`,`display_order`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,'aadhar','Aadhar Card','Aadhar Card',NULL,1,1,'ACME001','2026-10-08 10:38:58','ACME001','2026-10-08 10:38:58');

/*Table structure for table `emp_address` */

DROP TABLE IF EXISTS `emp_address`;

CREATE TABLE `emp_address` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(40) NOT NULL,
  `address_type` varchar(10) NOT NULL,
  `address_line` varchar(500) NOT NULL COMMENT 'Full address (free text, as in Excel)',
  `city` varchar(100) DEFAULT NULL,
  `district` varchar(100) DEFAULT NULL,
  `state_id` bigint DEFAULT NULL COMMENT '-> state_master.oid',
  `pincode` char(6) DEFAULT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_address_emp_type` (`emp_id`,`address_type`),
  KEY `idx_address_state` (`state_id`),
  CONSTRAINT `fk_address_emp` FOREIGN KEY (`emp_id`) REFERENCES `emp_detail` (`emp_id`),
  CONSTRAINT `fk_address_state` FOREIGN KEY (`state_id`) REFERENCES `state_master` (`oid`),
  CONSTRAINT `chk_address_pin` CHECK (((`pincode` is null) or regexp_like(`pincode`,_utf8mb4'^[1-9][0-9]{5}$'))),
  CONSTRAINT `chk_address_type` CHECK ((`address_type` in (_utf8mb4'PRESENT',_utf8mb4'PERMANENT')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `emp_address` */

/*Table structure for table `emp_app_setting` */

DROP TABLE IF EXISTS `emp_app_setting`;

CREATE TABLE `emp_app_setting` (
  `emp_id` varchar(40) NOT NULL,
  `expense_group_id` int DEFAULT NULL,
  `app_access_enabled` tinyint(1) NOT NULL DEFAULT '1' COMMENT 'Reporting App Access Enable/Disable',
  `stop_reporting` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Start/Stop reporting: TRUE = cannot submit DCR',
  `geo_fencing_enabled` tinyint(1) NOT NULL DEFAULT '0',
  `lock_period_days` smallint unsigned NOT NULL DEFAULT '20',
  `lock_web_dcr` tinyint(1) NOT NULL DEFAULT '0',
  `all_day_working` tinyint(1) NOT NULL DEFAULT '0',
  `auto_mail` tinyint(1) NOT NULL DEFAULT '0',
  `is_starsfa` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  `updated_by` varchar(30) DEFAULT NULL,
  `version` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`emp_id`),
  KEY `idx_app_expense` (`expense_group_id`),
  CONSTRAINT `fk_app_emp` FOREIGN KEY (`emp_id`) REFERENCES `emp_detail` (`emp_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `emp_app_setting` */

/*Table structure for table `emp_assignment_history` */

DROP TABLE IF EXISTS `emp_assignment_history`;

CREATE TABLE `emp_assignment_history` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(40) NOT NULL,
  `division_id` bigint DEFAULT NULL,
  `state_id` bigint DEFAULT NULL,
  `hq_id` bigint DEFAULT NULL,
  `designation_id` int DEFAULT NULL,
  `manager_id` varchar(40) DEFAULT NULL,
  `effective_from` date NOT NULL,
  `effective_to` date DEFAULT NULL COMMENT 'NULL = current',
  `change_reason` varchar(30) DEFAULT NULL COMMENT 'JOINING / TRANSFER / PROMOTION / MANAGER_CHANGE / MIGRATION',
  `remarks` varchar(255) DEFAULT NULL,
  `created_by` varchar(30) DEFAULT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `idx_hist_emp_from` (`emp_id`,`effective_from`),
  KEY `idx_hist_mgr` (`manager_id`,`effective_from`),
  KEY `idx_hist_hq` (`hq_id`,`effective_from`),
  KEY `fk_hist_div` (`division_id`),
  KEY `fk_hist_st` (`state_id`),
  KEY `fk_hist_des` (`designation_id`),
  CONSTRAINT `fk_hist_des` FOREIGN KEY (`designation_id`) REFERENCES `designation_master` (`id`),
  CONSTRAINT `fk_hist_div` FOREIGN KEY (`division_id`) REFERENCES `division_master` (`oid`),
  CONSTRAINT `fk_hist_emp` FOREIGN KEY (`emp_id`) REFERENCES `emp_detail` (`emp_id`),
  CONSTRAINT `fk_hist_hq` FOREIGN KEY (`hq_id`) REFERENCES `hq_master` (`oid`),
  CONSTRAINT `fk_hist_mgr` FOREIGN KEY (`manager_id`) REFERENCES `emp_detail` (`emp_id`),
  CONSTRAINT `fk_hist_st` FOREIGN KEY (`state_id`) REFERENCES `state_master` (`oid`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `emp_assignment_history` */

insert  into `emp_assignment_history`(`id`,`emp_id`,`division_id`,`state_id`,`hq_id`,`designation_id`,`manager_id`,`effective_from`,`effective_to`,`change_reason`,`remarks`,`created_by`,`created_at`) values (1,'ACM206',1,1,1,1,NULL,'2026-10-26','2026-10-26','JOINING',NULL,'ACME001','2026-10-26 13:02:36.741'),(2,'ACM207',NULL,NULL,NULL,2,NULL,'2026-10-26','2026-10-26','JOINING',NULL,'ACME001','2026-10-26 13:02:58.865'),(3,'ACM208',NULL,NULL,NULL,3,NULL,'2026-10-26',NULL,'JOINING',NULL,'ACME001','2026-10-26 13:03:26.093'),(4,'ACM209',NULL,NULL,NULL,4,NULL,'2026-10-26','2026-10-26','JOINING',NULL,'ACME001','2026-10-26 13:03:38.623'),(5,'ACM210',NULL,NULL,NULL,5,NULL,'2026-10-26','2026-10-26','JOINING',NULL,'ACME001','2026-10-26 13:03:55.323'),(6,'ACM211',NULL,NULL,NULL,6,NULL,'2026-10-26',NULL,'JOINING',NULL,'ACME001','2026-10-26 13:04:05.392'),(7,'ACM212',NULL,NULL,NULL,7,NULL,'2026-10-26','2026-10-26','JOINING',NULL,'ACME001','2026-10-26 13:04:16.045'),(8,'ACM213',NULL,NULL,NULL,8,NULL,'2026-10-26',NULL,'JOINING',NULL,'ACME001','2026-10-26 13:04:30.163'),(9,'ACM214',NULL,NULL,NULL,9,NULL,'2026-10-26',NULL,'JOINING',NULL,'ACME001','2026-10-26 13:04:45.010'),(10,'ACM215',NULL,NULL,NULL,10,NULL,'2026-10-26',NULL,'JOINING',NULL,'ACME001','2026-10-26 13:05:04.666'),(11,'ACM216',NULL,NULL,NULL,11,NULL,'2026-10-26',NULL,'JOINING',NULL,'ACME001','2026-10-26 13:05:15.796'),(12,'ACM217',NULL,NULL,NULL,12,NULL,'2026-10-26',NULL,'JOINING',NULL,'ACME001','2026-10-26 13:05:26.765'),(13,'ACM206',1,1,1,1,'ACM207','2026-10-26',NULL,'MANAGER_CHANGE',NULL,'ACME001','2026-10-26 13:06:30.215'),(14,'ACM212',NULL,NULL,NULL,7,'ACM213','2026-10-26',NULL,'MANAGER_CHANGE',NULL,'ACME001','2026-10-26 13:07:08.089'),(15,'ACM207',NULL,NULL,NULL,2,'ACM213','2026-10-26',NULL,'MANAGER_CHANGE',NULL,'ACME001','2026-10-26 13:07:26.989'),(16,'ACM210',NULL,NULL,NULL,5,'ACM213','2026-10-26',NULL,'MANAGER_CHANGE',NULL,'ACME001','2026-10-26 13:07:39.621'),(17,'ACM209',NULL,NULL,NULL,4,'ACM213','2026-10-26',NULL,'MANAGER_CHANGE',NULL,'ACME001','2026-10-26 13:07:50.944'),(18,'ACM205',1,NULL,NULL,NULL,'ACM208','2026-10-26',NULL,'MANAGER_CHANGE',NULL,'ACME001','2026-10-26 13:30:09.352'),(19,'ACM218',NULL,NULL,NULL,3,NULL,'2026-11-04',NULL,'JOINING',NULL,'ACME001','2026-11-04 13:22:27.662'),(20,'ACM219',NULL,NULL,NULL,1,'ACM218','2026-11-04',NULL,'JOINING',NULL,'ACME001','2026-11-04 13:22:27.879'),(21,'ACM220',NULL,NULL,NULL,1,NULL,'2026-11-04',NULL,'JOINING',NULL,'ACME001','2026-11-04 13:22:28.690');

/*Table structure for table `emp_bank_account` */

DROP TABLE IF EXISTS `emp_bank_account`;

CREATE TABLE `emp_bank_account` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(40) NOT NULL,
  `bank_id` bigint unsigned DEFAULT NULL COMMENT '-> bank_master.id',
  `ifsc_code` char(11) DEFAULT NULL,
  `account_no` varchar(20) NOT NULL,
  `branch_name` varchar(150) DEFAULT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `primary_marker` tinyint GENERATED ALWAYS AS (if(((0 <> `is_primary`) and (0 <> `is_active`)),1,NULL)) STORED COMMENT 'not mapped in JPA',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_bank_one_primary` (`emp_id`,`primary_marker`),
  UNIQUE KEY `uk_bank_emp_acc` (`emp_id`,`account_no`,`ifsc_code`),
  KEY `idx_bank_bank` (`bank_id`),
  CONSTRAINT `fk_bankacc_bank` FOREIGN KEY (`bank_id`) REFERENCES `bank_master` (`id`),
  CONSTRAINT `fk_bankacc_emp` FOREIGN KEY (`emp_id`) REFERENCES `emp_detail` (`emp_id`),
  CONSTRAINT `chk_bank_acc` CHECK (regexp_like(`account_no`,_utf8mb4'^[0-9]{6,20}$')),
  CONSTRAINT `chk_bank_ifsc` CHECK (((`ifsc_code` is null) or regexp_like(`ifsc_code`,_utf8mb4'^[A-Z]{4}0[A-Z0-9]{6}$',_utf8mb4'c')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `emp_bank_account` */

/*Table structure for table `emp_child` */

DROP TABLE IF EXISTS `emp_child`;

CREATE TABLE `emp_child` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(40) NOT NULL,
  `child_name` varchar(150) NOT NULL,
  `gender` varchar(10) DEFAULT NULL,
  `dob` date DEFAULT NULL,
  `sort_order` tinyint unsigned NOT NULL DEFAULT '1',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `idx_child_emp` (`emp_id`,`sort_order`),
  CONSTRAINT `fk_child_emp` FOREIGN KEY (`emp_id`) REFERENCES `emp_detail` (`emp_id`),
  CONSTRAINT `chk_child_gender` CHECK (((`gender` is null) or (`gender` in (_utf8mb4'MALE',_utf8mb4'FEMALE',_utf8mb4'OTHER'))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `emp_child` */

/*Table structure for table `emp_credential_dispatch` */

DROP TABLE IF EXISTS `emp_credential_dispatch`;

CREATE TABLE `emp_credential_dispatch` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(40) NOT NULL,
  `channel` varchar(10) NOT NULL,
  `sent_to` varchar(150) NOT NULL,
  `dispatch_status` varchar(10) NOT NULL DEFAULT 'PENDING',
  `provider_msg_id` varchar(100) DEFAULT NULL,
  `error_message` varchar(500) DEFAULT NULL,
  `retry_count` tinyint unsigned NOT NULL DEFAULT '0',
  `requested_by` varchar(30) DEFAULT NULL,
  `requested_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `sent_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_disp_emp` (`emp_id`,`requested_at`),
  KEY `idx_disp_status` (`dispatch_status`,`requested_at`) COMMENT 'retry worker picks PENDING/FAILED',
  CONSTRAINT `fk_disp_emp` FOREIGN KEY (`emp_id`) REFERENCES `emp_detail` (`emp_id`),
  CONSTRAINT `chk_disp_channel` CHECK ((`channel` in (_utf8mb4'WHATSAPP',_utf8mb4'EMAIL',_utf8mb4'SMS'))),
  CONSTRAINT `chk_disp_status` CHECK ((`dispatch_status` in (_utf8mb4'PENDING',_utf8mb4'SENT',_utf8mb4'FAILED')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `emp_credential_dispatch` */

/*Table structure for table `emp_detail` */

DROP TABLE IF EXISTS `emp_detail`;

CREATE TABLE `emp_detail` (
  `emp_id` varchar(40) NOT NULL COMMENT 'Business key e.g. EMP-001 (matches AppUser.emp_id / JWT emp_id claim)',
  `emp_code` varchar(30) NOT NULL COMMENT 'Employee Code e.g. 005418 (legacy/display code, distinct from emp_id)',
  `salutation` varchar(20) DEFAULT NULL COMMENT 'value from salutation_master, e.g. Mr.',
  `emp_name` varchar(150) NOT NULL COMMENT 'As per Aadhaar',
  `division_id` bigint DEFAULT NULL COMMENT '-> division_master.oid (NULL for a company-wide role like Super Admin)',
  `state_id` bigint DEFAULT NULL COMMENT '-> state_master.oid',
  `hq_id` bigint DEFAULT NULL COMMENT '-> hq_master.oid',
  `designation` int DEFAULT NULL,
  `manager_id` varchar(40) DEFAULT NULL COMMENT 'Immediate Manager -> emp_detail.emp_id',
  `gender` varchar(10) DEFAULT NULL,
  `date_of_joining` date DEFAULT NULL,
  `reporting_date` date DEFAULT NULL,
  `mobile` char(10) DEFAULT NULL,
  `official_email` varchar(150) DEFAULT NULL,
  `department` varchar(100) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `is_office_staff` tinyint(1) NOT NULL DEFAULT '0',
  `is_confirmed` tinyint(1) NOT NULL DEFAULT '0',
  `confirmation_date` date DEFAULT NULL,
  `resignation_date` date DEFAULT NULL,
  `last_working_date` date DEFAULT NULL,
  `photo_path` varchar(255) DEFAULT NULL,
  `photo_thumbnail_path` varchar(255) DEFAULT NULL,
  `profile_complete` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'app sets TRUE when all mandatory sections are filled',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `created_by` varchar(30) DEFAULT NULL,
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  `updated_by` varchar(30) DEFAULT NULL,
  `version` int NOT NULL DEFAULT '0' COMMENT 'JPA @Version optimistic lock',
  `is_vacant` tinyint(1) NOT NULL DEFAULT '0' COMMENT '1 = vacant position, login refused',
  PRIMARY KEY (`emp_id`),
  UNIQUE KEY `uk_emp_code` (`emp_code`),
  UNIQUE KEY `uk_emp_official_mail` (`official_email`),
  KEY `idx_emp_designation` (`designation`),
  KEY `idx_emp_hq` (`hq_id`),
  KEY `idx_emp_state` (`state_id`),
  KEY `idx_emp_mobile` (`mobile`),
  KEY `idx_emp_name` (`emp_name`),
  KEY `idx_emp_manager` (`manager_id`,`is_active`),
  KEY `idx_emp_div_state_hq` (`division_id`,`state_id`,`hq_id`,`is_active`),
  CONSTRAINT `fk_emp_designation` FOREIGN KEY (`designation`) REFERENCES `designation_master` (`id`),
  CONSTRAINT `fk_emp_division` FOREIGN KEY (`division_id`) REFERENCES `division_master` (`oid`),
  CONSTRAINT `fk_emp_hq` FOREIGN KEY (`hq_id`) REFERENCES `hq_master` (`oid`),
  CONSTRAINT `fk_emp_manager` FOREIGN KEY (`manager_id`) REFERENCES `emp_detail` (`emp_id`),
  CONSTRAINT `fk_emp_state` FOREIGN KEY (`state_id`) REFERENCES `state_master` (`oid`),
  CONSTRAINT `chk_emp_gender` CHECK (((`gender` is null) or (`gender` in (_utf8mb4'MALE',_utf8mb4'FEMALE',_utf8mb4'OTHER')))),
  CONSTRAINT `chk_emp_mobile` CHECK (((`mobile` is null) or regexp_like(`mobile`,_utf8mb4'^[6-9][0-9]{9}$')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC;

/*Data for the table `emp_detail` */

insert  into `emp_detail`(`emp_id`,`emp_code`,`salutation`,`emp_name`,`division_id`,`state_id`,`hq_id`,`designation`,`manager_id`,`gender`,`date_of_joining`,`reporting_date`,`mobile`,`official_email`,`department`,`is_active`,`is_office_staff`,`is_confirmed`,`confirmation_date`,`resignation_date`,`last_working_date`,`photo_path`,`photo_thumbnail_path`,`profile_complete`,`created_at`,`created_by`,`updated_at`,`updated_by`,`version`,`is_vacant`) values ('ACM205','ACM205',NULL,'Prince',1,NULL,NULL,NULL,'ACM208','MALE','2026-10-07',NULL,'9973276457','prince@gmail.com','Sales',1,0,0,NULL,NULL,NULL,NULL,NULL,1,'2026-10-07 10:51:51.558','ACME001','2026-10-26 08:00:09.328','ACME001',1,0),('ACM206','ACM206','Mr.','User',1,1,1,1,'ACM207',NULL,NULL,NULL,'9973276457',NULL,NULL,1,0,0,NULL,NULL,NULL,NULL,NULL,0,'2026-10-26 07:32:36.695','ACME001','2026-10-26 07:36:30.194','ACME001',1,0),('ACM207','ACM207','Dr.','Sr User',NULL,NULL,NULL,2,'ACM213',NULL,NULL,NULL,'9973276457',NULL,NULL,1,0,0,NULL,NULL,NULL,NULL,NULL,0,'2026-10-26 07:32:58.851','ACME001','2026-10-26 07:37:26.978','ACME001',1,0),('ACM208','ACM208',NULL,'Manager',NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,'9973276457',NULL,NULL,1,0,0,NULL,NULL,NULL,NULL,NULL,0,'2026-10-26 07:33:26.079','ACME001','2026-10-26 07:33:26.085','ACME001',0,0),('ACM209','ACM209',NULL,'Sr Manager',NULL,NULL,NULL,4,'ACM213',NULL,NULL,NULL,'9973276457',NULL,NULL,1,0,0,NULL,NULL,NULL,NULL,NULL,0,'2026-10-26 07:33:38.615','ACME001','2026-10-26 07:37:50.936','ACME001',1,0),('ACM210','ACM210',NULL,'Rsm',NULL,NULL,NULL,5,'ACM213',NULL,NULL,NULL,'9973276457',NULL,NULL,1,0,0,NULL,NULL,NULL,NULL,NULL,0,'2026-10-26 07:33:55.314','ACME001','2026-10-26 07:37:39.611','ACME001',1,0),('ACM211','ACM211',NULL,'SR RSM',NULL,NULL,NULL,6,NULL,NULL,NULL,NULL,'9973276457',NULL,NULL,1,0,0,NULL,NULL,NULL,NULL,NULL,0,'2026-10-26 07:34:05.384','ACME001','2026-10-26 07:34:05.387','ACME001',0,0),('ACM212','ACM212',NULL,'zsm',NULL,NULL,NULL,7,'ACM213',NULL,NULL,NULL,'9973276457',NULL,NULL,1,0,0,NULL,NULL,NULL,NULL,NULL,0,'2026-10-26 07:34:16.038','ACME001','2026-10-26 07:37:08.080','ACME001',1,0),('ACM213','ACM213',NULL,'SR ZSM',NULL,NULL,NULL,8,NULL,NULL,NULL,NULL,'9973276457',NULL,NULL,1,0,0,NULL,NULL,NULL,NULL,NULL,0,'2026-10-26 07:34:30.155','ACME001','2026-10-26 07:34:30.157','ACME001',0,0),('ACM214','ACM214',NULL,'Sales Head',NULL,NULL,NULL,9,NULL,NULL,NULL,NULL,'9973276457',NULL,NULL,1,0,0,NULL,NULL,NULL,NULL,NULL,0,'2026-10-26 07:34:44.998','ACME001','2026-10-26 07:34:45.001','ACME001',0,0),('ACM215','ACM215',NULL,'Analyst',NULL,NULL,NULL,10,NULL,NULL,NULL,NULL,'9973276457',NULL,NULL,1,0,0,NULL,NULL,NULL,NULL,NULL,0,'2026-10-26 07:35:04.659','ACME001','2026-10-26 07:35:04.661','ACME001',0,0),('ACM216','ACM216',NULL,'HR',NULL,NULL,NULL,11,NULL,NULL,NULL,NULL,'9973276457',NULL,NULL,1,0,0,NULL,NULL,NULL,NULL,NULL,0,'2026-10-26 07:35:15.791','ACME001','2026-10-26 07:35:15.792','ACME001',0,0),('ACM217','ACM217',NULL,'Admin',NULL,NULL,NULL,12,NULL,NULL,NULL,NULL,'9973276457',NULL,NULL,1,0,0,NULL,NULL,NULL,NULL,NULL,0,'2026-10-26 07:35:26.757','ACME001','2026-10-26 07:35:26.759','ACME001',0,0),('ACM218','ACM218',NULL,'Test Manager',NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,'9876500001',NULL,NULL,1,0,0,NULL,NULL,NULL,NULL,NULL,0,'2026-11-04 07:52:27.619','ACME001','2026-11-04 07:52:27.624','ACME001',0,0),('ACM219','ACM219',NULL,'Test User One',NULL,NULL,NULL,1,'ACM218',NULL,NULL,NULL,'9876500002',NULL,NULL,1,0,0,NULL,NULL,NULL,NULL,NULL,0,'2026-11-04 07:52:27.866','ACME001','2026-11-04 07:55:27.294','ACM218',1,0),('ACM220','ACM220',NULL,'Test User Two',NULL,NULL,NULL,1,NULL,NULL,NULL,NULL,'9876500003',NULL,NULL,1,0,0,NULL,NULL,NULL,NULL,NULL,0,'2026-11-04 07:52:28.680','ACME001','2026-11-04 07:52:28.682','ACME001',0,0),('ACME001','ACME001',NULL,'Super Admin',NULL,NULL,NULL,13,NULL,NULL,NULL,NULL,'9973276457',NULL,NULL,1,0,1,NULL,NULL,NULL,NULL,NULL,0,'2026-10-07 15:52:16.173','system','2026-10-26 13:00:54.855','ACME001',3,0);

/*Table structure for table `emp_detail_legacy_backup` */

DROP TABLE IF EXISTS `emp_detail_legacy_backup`;

CREATE TABLE `emp_detail_legacy_backup` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(40) NOT NULL,
  `emp_code` varchar(30) NOT NULL,
  `emp_name` varchar(150) NOT NULL,
  `father_name` varchar(150) DEFAULT NULL,
  `division_id` varchar(10) DEFAULT NULL,
  `division_name` varchar(150) DEFAULT NULL,
  `designation` varchar(100) DEFAULT NULL,
  `emp_level` tinyint unsigned DEFAULT NULL,
  `reporting_manager_id` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `department` varchar(120) DEFAULT NULL,
  `state_id` int unsigned DEFAULT NULL,
  `district_id` int unsigned DEFAULT NULL,
  `gender` enum('Male','Female','Other') DEFAULT NULL,
  `marital_status` enum('SINGLE','MARRIED','DIVORCED','WIDOWED','SEPARATED','NOT_SPECIFIED') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT 'SINGLE',
  `date_of_birth` date DEFAULT NULL,
  `anniversary_date` date DEFAULT NULL,
  `qualification` varchar(150) DEFAULT NULL,
  `city` varchar(120) DEFAULT NULL,
  `correspondence_address` varchar(500) DEFAULT NULL,
  `permanent_address` varchar(500) DEFAULT NULL,
  `mobile_number` varchar(15) DEFAULT NULL,
  `phone_number` varchar(20) DEFAULT NULL,
  `email` varchar(120) DEFAULT NULL,
  `emergency_contact_number` varchar(15) DEFAULT NULL,
  `nominee_name` varchar(120) DEFAULT NULL,
  `nominee_relationship` varchar(30) DEFAULT NULL,
  `pan_number` char(10) DEFAULT NULL,
  `pf_number` varchar(30) DEFAULT NULL,
  `esi_number` varchar(30) DEFAULT NULL,
  `uan_number` varchar(20) DEFAULT NULL,
  `other_id_card_no` varchar(50) DEFAULT NULL,
  `bank_account_number` varchar(20) DEFAULT NULL,
  `bank_name` varchar(120) DEFAULT NULL,
  `bank_branch` varchar(120) DEFAULT NULL,
  `ifsc_code` char(11) DEFAULT NULL,
  `date_of_joining` date DEFAULT NULL,
  `experience` varchar(100) DEFAULT NULL,
  `previous_experience` varchar(500) DEFAULT NULL,
  `salary` decimal(12,2) DEFAULT NULL,
  `confirmation_status` tinyint NOT NULL DEFAULT '0',
  `reporting_date` date DEFAULT NULL,
  `photo_path` varchar(255) DEFAULT NULL,
  `shirt_size` tinyint unsigned DEFAULT NULL,
  `dcr_lock_period_days` smallint unsigned DEFAULT NULL,
  `status` enum('Active','Inactive') NOT NULL DEFAULT 'Active',
  `is_office_staff` tinyint(1) NOT NULL DEFAULT '0',
  `is_resigned` tinyint(1) NOT NULL DEFAULT '0',
  `all_day_working` tinyint(1) NOT NULL DEFAULT '0',
  `stop_reporting` tinyint(1) NOT NULL DEFAULT '0' COMMENT '1 = user cannot submit DCR',
  `auto_mail_enabled` tinyint(1) NOT NULL DEFAULT '0',
  `is_logged_out` tinyint(1) NOT NULL DEFAULT '0',
  `app_version` varbinary(100) DEFAULT NULL,
  `remarks` text,
  `created_by` varchar(30) DEFAULT NULL,
  `updated_by` varchar(30) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_emp_detail_code` (`emp_code`),
  UNIQUE KEY `uq_emp_detail_emp_id` (`emp_id`),
  KEY `idx_emp_detail_manager` (`reporting_manager_id`),
  KEY `idx_emp_detail_designation` (`designation`),
  KEY `idx_emp_detail_state` (`state_id`),
  KEY `idx_emp_detail_district` (`district_id`),
  KEY `idx_emp_detail_status_level` (`status`,`emp_level`),
  KEY `idx_emp_detail_mobile` (`mobile_number`),
  KEY `idx_emp_detail_email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `emp_detail_legacy_backup` */

insert  into `emp_detail_legacy_backup`(`id`,`emp_id`,`emp_code`,`emp_name`,`father_name`,`division_id`,`division_name`,`designation`,`emp_level`,`reporting_manager_id`,`department`,`state_id`,`district_id`,`gender`,`marital_status`,`date_of_birth`,`anniversary_date`,`qualification`,`city`,`correspondence_address`,`permanent_address`,`mobile_number`,`phone_number`,`email`,`emergency_contact_number`,`nominee_name`,`nominee_relationship`,`pan_number`,`pf_number`,`esi_number`,`uan_number`,`other_id_card_no`,`bank_account_number`,`bank_name`,`bank_branch`,`ifsc_code`,`date_of_joining`,`experience`,`previous_experience`,`salary`,`confirmation_status`,`reporting_date`,`photo_path`,`shirt_size`,`dcr_lock_period_days`,`status`,`is_office_staff`,`is_resigned`,`all_day_working`,`stop_reporting`,`auto_mail_enabled`,`is_logged_out`,`app_version`,`remarks`,`created_by`,`updated_by`,`created_at`,`updated_at`) values (1,'AWP200','SUPERADMIN','Super Admin',NULL,NULL,NULL,'4',21,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,'Active',0,0,0,0,0,0,NULL,NULL,'system',NULL,'2026-09-08 14:49:23','2026-09-08 17:37:28');

/*Table structure for table `emp_document` */

DROP TABLE IF EXISTS `emp_document`;

CREATE TABLE `emp_document` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(40) NOT NULL,
  `document_type_id` bigint unsigned NOT NULL COMMENT '-> document_master.id',
  `document_no` varchar(50) DEFAULT NULL COMMENT 'number printed on the document',
  `remarks` varchar(255) DEFAULT NULL,
  `original_name` varchar(255) NOT NULL,
  `storage_key` varchar(500) NOT NULL COMMENT 'object key / relative path',
  `thumbnail_path` varchar(255) DEFAULT NULL,
  `thumbnail_type` varchar(100) DEFAULT NULL,
  `mime_type` varchar(100) DEFAULT NULL,
  `file_size_bytes` int unsigned DEFAULT NULL,
  `sha256` char(64) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `uploaded_by` varchar(30) DEFAULT NULL,
  `uploaded_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `idx_doc_emp_type` (`emp_id`,`document_type_id`,`is_active`),
  KEY `idx_doc_type` (`document_type_id`),
  CONSTRAINT `fk_doc_emp` FOREIGN KEY (`emp_id`) REFERENCES `emp_detail` (`emp_id`),
  CONSTRAINT `fk_doc_type` FOREIGN KEY (`document_type_id`) REFERENCES `document_master` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `emp_document` */

/*Table structure for table `emp_emergency_contact` */

DROP TABLE IF EXISTS `emp_emergency_contact`;

CREATE TABLE `emp_emergency_contact` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(40) NOT NULL,
  `contact_name` varchar(150) DEFAULT NULL COMMENT 'NULL only for legacy rows',
  `relationship_id` int DEFAULT NULL,
  `contact_no_1` varchar(15) NOT NULL,
  `contact_no_2` varchar(15) DEFAULT NULL,
  `priority` tinyint unsigned NOT NULL DEFAULT '1',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `idx_emerg_emp` (`emp_id`,`priority`),
  KEY `idx_emerg_rel` (`relationship_id`),
  CONSTRAINT `fk_emerg_emp` FOREIGN KEY (`emp_id`) REFERENCES `emp_detail` (`emp_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `emp_emergency_contact` */

/*Table structure for table `emp_hierarchy` */

DROP TABLE IF EXISTS `emp_hierarchy`;

CREATE TABLE `emp_hierarchy` (
  `ancestor_id` varchar(40) NOT NULL,
  `descendant_id` varchar(40) NOT NULL,
  `depth` tinyint unsigned NOT NULL,
  PRIMARY KEY (`ancestor_id`,`descendant_id`),
  KEY `idx_hier_desc` (`descendant_id`,`depth`),
  CONSTRAINT `fk_hier_anc` FOREIGN KEY (`ancestor_id`) REFERENCES `emp_detail` (`emp_id`),
  CONSTRAINT `fk_hier_desc` FOREIGN KEY (`descendant_id`) REFERENCES `emp_detail` (`emp_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `emp_hierarchy` */

/*Table structure for table `emp_login` */

DROP TABLE IF EXISTS `emp_login`;

CREATE TABLE `emp_login` (
  `emp_id` varchar(40) NOT NULL,
  `login_id` varchar(30) NOT NULL COMMENT 'Auto generated',
  `password_hash` varchar(100) DEFAULT NULL COMMENT 'BCrypt/Argon2 hash. NEVER plain text. NULL = must set password',
  `must_change_password` tinyint(1) NOT NULL DEFAULT '1',
  `password_changed_at` datetime(3) DEFAULT NULL,
  `failed_attempts` tinyint unsigned NOT NULL DEFAULT '0',
  `locked_until` datetime(3) DEFAULT NULL,
  `force_logout` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'legacy isLogout',
  `last_login_at` datetime(3) DEFAULT NULL,
  `app_version` int NOT NULL DEFAULT '0',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  `version` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`emp_id`),
  UNIQUE KEY `uk_login_id` (`login_id`),
  CONSTRAINT `fk_login_emp` FOREIGN KEY (`emp_id`) REFERENCES `emp_detail` (`emp_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `emp_login` */

/*Table structure for table `emp_nominee` */

DROP TABLE IF EXISTS `emp_nominee`;

CREATE TABLE `emp_nominee` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(40) NOT NULL,
  `nominee_type` varchar(12) NOT NULL,
  `nominee_name` varchar(150) NOT NULL,
  `relationship_id` int DEFAULT NULL,
  `nominee_dob` date DEFAULT NULL,
  `contact_no` char(10) DEFAULT NULL,
  `share_pct` decimal(5,2) NOT NULL DEFAULT '100.00',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `idx_nominee_emp_type` (`emp_id`,`nominee_type`),
  KEY `idx_nominee_rel` (`relationship_id`),
  CONSTRAINT `fk_nominee_emp` FOREIGN KEY (`emp_id`) REFERENCES `emp_detail` (`emp_id`),
  CONSTRAINT `chk_nominee_mob` CHECK (((`contact_no` is null) or regexp_like(`contact_no`,_utf8mb4'^[0-9]{10}$'))),
  CONSTRAINT `chk_nominee_share` CHECK (((`share_pct` > 0) and (`share_pct` <= 100))),
  CONSTRAINT `chk_nominee_type` CHECK ((`nominee_type` in (_utf8mb4'ESI',_utf8mb4'PF',_utf8mb4'GRATUITY',_utf8mb4'MEDICLAIM')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `emp_nominee` */

/*Table structure for table `emp_personal` */

DROP TABLE IF EXISTS `emp_personal`;

CREATE TABLE `emp_personal` (
  `emp_id` varchar(40) NOT NULL,
  `dob` date DEFAULT NULL COMMENT 'As per Aadhaar',
  `father_name` varchar(150) DEFAULT NULL,
  `mother_name` varchar(150) DEFAULT NULL,
  `marital_status` varchar(10) DEFAULT NULL,
  `anniversary_date` date DEFAULT NULL,
  `spouse_name` varchar(150) DEFAULT NULL,
  `qualification_id` bigint unsigned DEFAULT NULL COMMENT '-> degree_master.id',
  `qualification_detail` varchar(150) DEFAULT NULL COMMENT 'e.g. B.Pharm / free text when Others',
  `blood_group` varchar(3) DEFAULT NULL,
  `personal_email` varchar(150) DEFAULT NULL,
  `landline_no` varchar(20) DEFAULT NULL,
  `total_experience_yrs` decimal(4,1) DEFAULT NULL COMMENT 'Excel: Experience (years)',
  `shirt_size` tinyint unsigned DEFAULT NULL,
  `remarks` varchar(1000) DEFAULT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  `version` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`emp_id`),
  UNIQUE KEY `uk_personal_email` (`personal_email`),
  KEY `idx_personal_dob` (`dob`),
  KEY `idx_personal_anniv` (`anniversary_date`),
  KEY `idx_personal_qual` (`qualification_id`),
  CONSTRAINT `fk_personal_emp` FOREIGN KEY (`emp_id`) REFERENCES `emp_detail` (`emp_id`),
  CONSTRAINT `fk_personal_qual` FOREIGN KEY (`qualification_id`) REFERENCES `degree_master` (`id`),
  CONSTRAINT `chk_personal_blood` CHECK (((`blood_group` is null) or (`blood_group` in (_utf8mb4'A+',_utf8mb4'A-',_utf8mb4'B+',_utf8mb4'B-',_utf8mb4'AB+',_utf8mb4'AB-',_utf8mb4'O+',_utf8mb4'O-')))),
  CONSTRAINT `chk_personal_marital` CHECK (((`marital_status` is null) or (`marital_status` in (_utf8mb4'SINGLE',_utf8mb4'MARRIED'))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `emp_personal` */

insert  into `emp_personal`(`emp_id`,`dob`,`father_name`,`mother_name`,`marital_status`,`anniversary_date`,`spouse_name`,`qualification_id`,`qualification_detail`,`blood_group`,`personal_email`,`landline_no`,`total_experience_yrs`,`shirt_size`,`remarks`,`created_at`,`updated_at`,`version`) values ('ACME001','2026-10-08',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-10-08 15:37:04.489','2026-10-08 15:37:04.489',0);

/*Table structure for table `emp_prev_employment` */

DROP TABLE IF EXISTS `emp_prev_employment`;

CREATE TABLE `emp_prev_employment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(40) NOT NULL,
  `company_name` varchar(200) NOT NULL,
  `designation` varchar(100) DEFAULT NULL,
  `from_date` date DEFAULT NULL,
  `to_date` date DEFAULT NULL,
  `experience_yrs` decimal(4,1) DEFAULT NULL,
  `last_ctc` decimal(12,2) DEFAULT NULL COMMENT 'Annual CTC, numeric only',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `idx_prev_emp` (`emp_id`),
  CONSTRAINT `fk_prev_emp` FOREIGN KEY (`emp_id`) REFERENCES `emp_detail` (`emp_id`),
  CONSTRAINT `chk_prev_ctc` CHECK (((`last_ctc` is null) or (`last_ctc` >= 0))),
  CONSTRAINT `chk_prev_dates` CHECK (((`to_date` is null) or (`from_date` is null) or (`to_date` >= `from_date`)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `emp_prev_employment` */

/*Table structure for table `emp_statutory` */

DROP TABLE IF EXISTS `emp_statutory`;

CREATE TABLE `emp_statutory` (
  `emp_id` varchar(40) NOT NULL,
  `pan_no` char(10) DEFAULT NULL,
  `pf_no` varchar(30) DEFAULT NULL,
  `uan_no` char(12) DEFAULT NULL,
  `esi_no` varchar(20) DEFAULT NULL,
  `aadhaar_no` char(12) DEFAULT NULL,
  `mediclaim_policy_no` varchar(50) DEFAULT NULL COMMENT 'GP Mediclaim Insurance Number',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  `version` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`emp_id`),
  UNIQUE KEY `uk_stat_pan` (`pan_no`),
  UNIQUE KEY `uk_stat_uan` (`uan_no`),
  UNIQUE KEY `uk_stat_pf` (`pf_no`),
  UNIQUE KEY `uk_stat_esi` (`esi_no`),
  UNIQUE KEY `uk_stat_aadhaar_no` (`aadhaar_no`),
  CONSTRAINT `fk_stat_emp` FOREIGN KEY (`emp_id`) REFERENCES `emp_detail` (`emp_id`),
  CONSTRAINT `chk_stat_pan` CHECK (((`pan_no` is null) or regexp_like(`pan_no`,_utf8mb4'^[A-Z]{5}[0-9]{4}[A-Z]$',_utf8mb4'c'))),
  CONSTRAINT `chk_stat_uan` CHECK (((`uan_no` is null) or regexp_like(`uan_no`,_utf8mb4'^[0-9]{12}$')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `emp_statutory` */

/*Table structure for table `employee_legacy_backup` */

DROP TABLE IF EXISTS `employee_legacy_backup`;

CREATE TABLE `employee_legacy_backup` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `emp_name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `username` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `designation_oid` bigint DEFAULT NULL,
  `emp_level` int DEFAULT '1',
  `mobile` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `state_oid` bigint DEFAULT NULL,
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Y',
  `created_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `district_oid` bigint DEFAULT NULL,
  `dob` date DEFAULT NULL,
  `photo` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_emp_id` (`emp_id`),
  UNIQUE KEY `uq_emp_username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `employee_legacy_backup` */

insert  into `employee_legacy_backup`(`oid`,`emp_id`,`emp_name`,`username`,`password_hash`,`designation_oid`,`emp_level`,`mobile`,`email`,`state_oid`,`status`,`created_on`,`district_oid`,`dob`,`photo`) values (1,'ACME001','Acme Admin','admin','$2b$10$TMaeMErz4ptkuIJRjZMCtOc8kaQ0WFDkci2zvIe5n9/o0rWyISxqq',NULL,9,'9000000001','admin@acme.com',1,'Y','2026-07-18 20:41:43',NULL,NULL,NULL),(2,'ACME-ADMIN','Acme Admin','acme_admin','',1,9,'9000000059','admin@acme.com',1,'Y','2026-07-19 22:25:11',1,'1980-05-10',NULL),(3,'ACME-MGR','Acme Manager','acme_mgr','',2,5,'9000000087','mgr@acme.com',1,'Y','2026-07-19 22:25:11',1,'1985-08-15',NULL),(4,'ACME-REP1','Acme Rep 1','acme_rep1','',3,1,'9000000038','rep1@acme.com',1,'Y','2026-07-19 22:25:11',2,'1992-03-22',NULL),(5,'ACME-REP2','Acme Rep 2','acme_rep2','',3,1,'9000000061','rep2@acme.com',1,'Y','2026-07-19 22:25:11',2,'1994-11-05',NULL),(8,'ACME','Acme User','acme','',3,NULL,'9800000000','acme@acme.com',3,'Y','2026-07-28 16:23:16',2,'2026-07-28','data:image/jpeg;base64,/9j/4AAQSkZJRgABAQEBLAEsAAD/4QBWRXhpZgAATU0AKgAAAAgABAEaAAUAAAABAAAAPgEbAAUAAAABAAAARgEoAAMAAAABAAIAAAITAAMAAAABAAEAAAAAAAAAAAEsAAAAAQAAASwAAAAB/+0ALFBob3Rvc2hvcCAzLjAAOEJJTQQEAAAAAAAPHAFaAAMbJUccAQAAAgAEAP/hDW9odHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvADw/eHBhY2tldCBiZWdpbj0n77u/JyBpZD0nVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkJz8+Cjx4OnhtcG1ldGEgeG1sbnM6eD0nYWRvYmU6bnM6bWV0YS8nIHg6eG1wdGs9J0ltYWdlOjpFeGlmVG9vbCAxMS44OCc+CjxyZGY6UkRGIHhtbG5zOnJkZj0naHR0cDovL3d3dy53My5vcmcvMTk5OS8wMi8yMi1yZGYtc3ludGF4LW5zIyc+CgogPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9JycKICB4bWxuczp0aWZmPSdodHRwOi8vbnMuYWRvYmUuY29tL3RpZmYvMS4wLyc+CiAgPHRpZmY6UmVzb2x1dGlvblVuaXQ+MjwvdGlmZjpSZXNvbHV0aW9uVW5pdD4KICA8dGlmZjpYUmVzb2x1dGlvbj4zMDAvMTwvdGlmZjpYUmVzb2x1dGlvbj4KICA8dGlmZjpZUmVzb2x1dGlvbj4zMDAvMTwvdGlmZjpZUmVzb2x1dGlvbj4KIDwvcmRmOkRlc2NyaXB0aW9uPgoKIDxyZGY6RGVzY3JpcHRpb24gcmRmOmFib3V0PScnCiAgeG1sbnM6eG1wPSdodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvJz4KICA8eG1wOkNyZWF0b3JUb29sPkFkb2JlIFN0b2NrIFBsYXRmb3JtPC94bXA6Q3JlYXRvclRvb2w+CiA8L3JkZjpEZXNjcmlwdGlvbj4KCiA8cmRmOkRlc2NyaXB0aW9uIHJkZjphYm91dD0nJwogIHhtbG5zOnhtcE1NPSdodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvbW0vJz4KICA8eG1wTU06RG9jdW1lbnRJRD54bXAuaWlkOjMzMjAzYjk4LWRkODItNDA2Zi05ZTk5LTRhNWVjNGQ4MTkxZDwveG1wTU06RG9jdW1lbnRJRD4KICA8eG1wTU06SW5zdGFuY2VJRD5hZG9iZTpkb2NpZDpzdG9jazpiMzU1ZjczMi1kNzY1LTRlNjYtODcwZS0yMTAyNmY2MTNhMWU8L3htcE1NOkluc3RhbmNlSUQ+CiAgPHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD5hZG9iZTpkb2NpZDpzdG9jazoxMjA3NDg3MzI1PC94bXBNTTpPcmlnaW5hbERvY3VtZW50SUQ+CiA8L3JkZjpEZXNjcmlwdGlvbj4KPC9yZGY6UkRGPgo8L3g6eG1wbWV0YT4KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAKPD94cGFja2V0IGVuZD0ndyc/Pv/bAEMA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');

/*Table structure for table `expense_master` */

DROP TABLE IF EXISTS `expense_master`;

CREATE TABLE `expense_master` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `expense_code` varchar(30) NOT NULL,
  `expense_name` varchar(80) NOT NULL,
  `is_travel` tinyint(1) NOT NULL DEFAULT '0' COMMENT '1 = asks from / to area and km',
  `sort_order` smallint NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_expense_code` (`expense_code`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `expense_master` */

insert  into `expense_master`(`id`,`expense_code`,`expense_name`,`is_travel`,`sort_order`,`is_active`) values (1,'TRAVEL','Travel',1,1,1),(2,'FOOD','Food',0,2,1),(3,'STAY','Stay / Hotel',0,3,1),(4,'PARKING','Parking / Toll',0,4,1),(5,'GIFT','Gift to client',0,5,1),(6,'COURIER','Courier / Postage',0,6,1),(7,'OTHER','Other',0,9,1);

/*Table structure for table `holiday_assignment` */

DROP TABLE IF EXISTS `holiday_assignment`;

CREATE TABLE `holiday_assignment` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'row id',
  `holiday_id` int unsigned NOT NULL COMMENT '-> holiday_master.id',
  `target_type` varchar(5) NOT NULL COMMENT 'STATE (state_master.oid), HQ (hq_master.oid) or EMP (emp_detail.emp_id)',
  `target_value` varchar(40) NOT NULL COMMENT 'state oid / hq oid / emp_id',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_holiday_target` (`holiday_id`,`target_type`,`target_value`),
  KEY `ix_holiday_target` (`target_type`,`target_value`),
  CONSTRAINT `fk_ha_holiday` FOREIGN KEY (`holiday_id`) REFERENCES `holiday_master` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='holiday -> state / HQ / employee; none = everyone';

/*Data for the table `holiday_assignment` */

insert  into `holiday_assignment`(`id`,`holiday_id`,`target_type`,`target_value`) values (8,1,'EMP','ACM215'),(7,1,'EMP','ACM216'),(5,1,'HQ','1'),(6,1,'HQ','3'),(3,1,'STATE','1'),(4,1,'STATE','3'),(9,2,'EMP','ACM205'),(10,2,'EMP','ACM208'),(11,2,'EMP','ACM216');

/*Table structure for table `holiday_master` */

DROP TABLE IF EXISTS `holiday_master`;

CREATE TABLE `holiday_master` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'row id',
  `holiday_date` date NOT NULL COMMENT 'the day',
  `holiday_name` varchar(100) NOT NULL COMMENT 'Holi, Diwali, 2 October, 15 August ...',
  `remarks` varchar(250) DEFAULT NULL COMMENT 'shown with the holiday on the tour plan calendar',
  `is_active` tinyint(1) NOT NULL DEFAULT '1' COMMENT '1 = in force',
  `created_by` varchar(40) DEFAULT NULL COMMENT 'who added it',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(40) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_holiday` (`holiday_date`,`holiday_name`),
  KEY `ix_holiday_date` (`holiday_date`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='holidays; no rows in holiday_assignment = for everyone';

/*Data for the table `holiday_master` */

insert  into `holiday_master`(`id`,`holiday_date`,`holiday_name`,`remarks`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,'2026-11-07','Diwali (Deepavali) / Laxmi Pujan','Diwali (Deepavali) / Laxmi Pujan',1,'ACME001','2026-11-09 21:07:33','ACME001','2026-11-09 21:08:26'),(2,'2026-11-09','Bali Pratipada / Vikram Samvat New Year Day','Bali Pratipada / Vikram Samvat New Year Day',1,'ACME001','2026-11-09 21:09:52','ACME001','2026-11-09 21:10:11');

/*Table structure for table `hq_group_master` */

DROP TABLE IF EXISTS `hq_group_master`;

CREATE TABLE `hq_group_master` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `group_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `group_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `short_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `display_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_hq_group_code` (`group_code`),
  UNIQUE KEY `uk_hq_group_name` (`group_name`),
  KEY `idx_active` (`is_active`),
  KEY `idx_display_order` (`display_order`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `hq_group_master` */

insert  into `hq_group_master`(`id`,`group_code`,`group_name`,`short_name`,`description`,`display_order`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,'ULH','Ulhasnagar',NULL,NULL,10,1,'acme_admin','2026-08-05 07:03:08','acme_admin','2026-08-05 07:03:08'),(2,'THN','Thane',NULL,NULL,20,1,'acme_admin','2026-08-05 07:03:08','acme_admin','2026-08-05 07:03:08'),(3,'BYC','Byculla',NULL,NULL,30,1,'acme_admin','2026-08-05 07:03:08','acme_admin','2026-08-05 07:03:08'),(4,'PNV','Panvel',NULL,NULL,40,1,'acme_admin','2026-08-05 07:03:08','acme_admin','2026-08-05 07:03:08'),(5,'DEL','Delhi',NULL,NULL,50,1,'acme_admin','2026-08-05 07:03:08','acme_admin','2026-08-05 07:03:08');

/*Table structure for table `hq_master` */

DROP TABLE IF EXISTS `hq_master`;

CREATE TABLE `hq_master` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `hq_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `hq_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `state_oid` bigint DEFAULT NULL,
  `hq_group_id` bigint unsigned DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_hq_code` (`hq_code`),
  KEY `ix_hq_state` (`state_oid`),
  KEY `idx_hq_hq_group` (`hq_group_id`),
  CONSTRAINT `fk_hq_hq_group` FOREIGN KEY (`hq_group_id`) REFERENCES `hq_group_master` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `hq_master` */

insert  into `hq_master`(`oid`,`hq_code`,`hq_name`,`state_oid`,`hq_group_id`,`is_active`,`created_on`) values (1,'HQ-AHM','Ahmedabad HQ',1,NULL,1,'2026-07-18 20:41:43'),(2,'HQ-SUR','Surat HQ',1,NULL,1,'2026-07-18 20:41:43'),(3,'HQ-JAI','Jaipur HQ',2,NULL,1,'2026-07-18 20:41:43');

/*Table structure for table `hr_audit_log` */

DROP TABLE IF EXISTS `hr_audit_log`;

CREATE TABLE `hr_audit_log` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int unsigned NOT NULL DEFAULT '1',
  `at_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `by_emp_id` varchar(40) DEFAULT NULL,
  `by_name` varchar(120) DEFAULT NULL,
  `entity` varchar(40) NOT NULL COMMENT 'SETTING / BRANCH / DEPARTMENT / ... / LEAVE / SALARY / PAYROLL',
  `entity_id` varchar(60) DEFAULT NULL,
  `subject_emp_id` varchar(40) DEFAULT NULL COMMENT 'employee the change is about, if any',
  `action` varchar(12) NOT NULL COMMENT 'CREATE / UPDATE / DELETE',
  `field_name` varchar(60) DEFAULT NULL,
  `old_value` text,
  `new_value` text,
  `reason` varchar(300) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_hr_audit_entity` (`entity`,`entity_id`),
  KEY `ix_hr_audit_time` (`at_time`),
  KEY `ix_hr_audit_subject` (`subject_emp_id`)
) ENGINE=InnoDB AUTO_INCREMENT=94 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='append-only: rows are never updated or deleted';

/*Data for the table `hr_audit_log` */

insert  into `hr_audit_log`(`id`,`company_id`,`at_time`,`by_emp_id`,`by_name`,`entity`,`entity_id`,`subject_emp_id`,`action`,`field_name`,`old_value`,`new_value`,`reason`) values (1,1,'2026-11-10 14:05:46','ACME001','Super Admin','COMPANY','1',NULL,'UPDATE','legal_name','My Company','Optinfocom Private Limited','Company desitls'),(2,1,'2026-11-10 14:05:46','ACME001','Super Admin','COMPANY','1',NULL,'UPDATE','pan',NULL,'ABCDE1234F','Company desitls'),(3,1,'2026-11-10 14:05:46','ACME001','Super Admin','COMPANY','1',NULL,'UPDATE','trade_name',NULL,'Optinfocom Private Limited','Company desitls'),(4,1,'2026-11-10 14:06:26','ACME001','Super Admin','BRANCHES','1',NULL,'CREATE','code',NULL,'GU001',NULL),(5,1,'2026-11-10 14:06:26','ACME001','Super Admin','BRANCHES','1',NULL,'CREATE','is_active',NULL,'1',NULL),(6,1,'2026-11-10 14:06:26','ACME001','Super Admin','BRANCHES','1',NULL,'CREATE','name',NULL,'GU001',NULL),(7,1,'2026-11-10 14:06:26','ACME001','Super Admin','BRANCHES','1',NULL,'CREATE','sort_order',NULL,'0',NULL),(8,1,'2026-11-10 14:06:26','ACME001','Super Admin','BRANCHES','1',NULL,'CREATE','timezone',NULL,'Asia/Kolkata',NULL),(9,1,'2026-11-10 14:06:38','ACME001','Super Admin','DEPARTMENTS','1',NULL,'CREATE','code',NULL,'GU002',NULL),(10,1,'2026-11-10 14:06:38','ACME001','Super Admin','DEPARTMENTS','1',NULL,'CREATE','is_active',NULL,'1',NULL),(11,1,'2026-11-10 14:06:38','ACME001','Super Admin','DEPARTMENTS','1',NULL,'CREATE','name',NULL,'GU002',NULL),(12,1,'2026-11-10 14:06:38','ACME001','Super Admin','DEPARTMENTS','1',NULL,'CREATE','sort_order',NULL,'1',NULL),(13,1,'2026-11-10 14:07:18','ACME001','Super Admin','GRADES','1',NULL,'CREATE','code',NULL,'GU003',NULL),(14,1,'2026-11-10 14:07:18','ACME001','Super Admin','GRADES','1',NULL,'CREATE','is_active',NULL,'1',NULL),(15,1,'2026-11-10 14:07:18','ACME001','Super Admin','GRADES','1',NULL,'CREATE','name',NULL,'GU003',NULL),(16,1,'2026-11-10 14:07:18','ACME001','Super Admin','GRADES','1',NULL,'CREATE','sort_order',NULL,'2',NULL),(17,1,'2026-11-10 14:07:29','ACME001','Super Admin','COST_CENTERS','1',NULL,'CREATE','code',NULL,'GU004',NULL),(18,1,'2026-11-10 14:07:29','ACME001','Super Admin','COST_CENTERS','1',NULL,'CREATE','is_active',NULL,'1',NULL),(19,1,'2026-11-10 14:07:29','ACME001','Super Admin','COST_CENTERS','1',NULL,'CREATE','name',NULL,'GU004',NULL),(20,1,'2026-11-10 14:07:29','ACME001','Super Admin','COST_CENTERS','1',NULL,'CREATE','sort_order',NULL,'3',NULL),(21,1,'2026-11-10 14:07:55','ACME001','Super Admin','EMPLOYEE_TYPES','7',NULL,'CREATE','bonus_applicable',NULL,'1',NULL),(22,1,'2026-11-10 14:07:55','ACME001','Super Admin','EMPLOYEE_TYPES','7',NULL,'CREATE','code',NULL,'GU006',NULL),(23,1,'2026-11-10 14:07:55','ACME001','Super Admin','EMPLOYEE_TYPES','7',NULL,'CREATE','compoff_applicable',NULL,'1',NULL),(24,1,'2026-11-10 14:07:55','ACME001','Super Admin','EMPLOYEE_TYPES','7',NULL,'CREATE','esi_applicable',NULL,'1',NULL),(25,1,'2026-11-10 14:07:55','ACME001','Super Admin','EMPLOYEE_TYPES','7',NULL,'CREATE','gratuity_applicable',NULL,'1',NULL),(26,1,'2026-11-10 14:07:55','ACME001','Super Admin','EMPLOYEE_TYPES','7',NULL,'CREATE','is_active',NULL,'1',NULL),(27,1,'2026-11-10 14:07:55','ACME001','Super Admin','EMPLOYEE_TYPES','7',NULL,'CREATE','leave_applicable',NULL,'1',NULL),(28,1,'2026-11-10 14:07:55','ACME001','Super Admin','EMPLOYEE_TYPES','7',NULL,'CREATE','name',NULL,'GU006',NULL),(29,1,'2026-11-10 14:07:55','ACME001','Super Admin','EMPLOYEE_TYPES','7',NULL,'CREATE','pf_applicable',NULL,'1',NULL),(30,1,'2026-11-10 14:07:55','ACME001','Super Admin','EMPLOYEE_TYPES','7',NULL,'CREATE','probation_applicable',NULL,'1',NULL),(31,1,'2026-11-10 14:07:55','ACME001','Super Admin','EMPLOYEE_TYPES','7',NULL,'CREATE','sort_order',NULL,'5',NULL),(32,1,'2026-11-10 14:09:41','ACME001','Super Admin','SETTING','PF_EMPLOYER_EPF_RATE',NULL,'UPDATE','value@2026-11-10','3.67','13','ok'),(33,1,'2026-11-10 14:41:02','ACME001','Super Admin','LEAVE','1','ACME001','CREATE','application',NULL,'CL 2026-11-10 to 2026-11-12 (3 d, PENDING)','due to testing'),(34,1,'2026-11-10 14:42:24','ACM205','Prince','LEAVE','2','ACM205','CREATE','application',NULL,'CL 2026-11-10 to 2026-11-11 (2 d, PENDING)','Testing'),(35,1,'2026-11-10 14:42:54','ACME001','Super Admin','LEAVE','2','ACM205','UPDATE','status','PENDING','APPROVED',NULL),(36,1,'2026-11-10 14:44:18','ACM205','Prince','LEAVE','3','ACM205','CREATE','application',NULL,'SL 2026-11-12 to 2026-11-14 (2 d, PENDING)','Testing'),(37,1,'2026-11-10 14:44:58','ACME001','Super Admin','LEAVE','3','ACM205','UPDATE','status','PENDING','APPROVED',NULL),(38,1,'2026-11-10 15:00:25','ACME001','Super Admin','BRANCHES','2',NULL,'CREATE','city',NULL,'Ahmedabad',NULL),(39,1,'2026-11-10 15:00:25','ACME001','Super Admin','BRANCHES','2',NULL,'CREATE','code',NULL,'DUM-AMD',NULL),(40,1,'2026-11-10 15:00:25','ACME001','Super Admin','BRANCHES','2',NULL,'CREATE','is_active',NULL,'1',NULL),(41,1,'2026-11-10 15:00:25','ACME001','Super Admin','BRANCHES','2',NULL,'CREATE','name',NULL,'Dummy Ahmedabad HQ',NULL),(42,1,'2026-11-10 15:00:25','ACME001','Super Admin','BRANCHES','2',NULL,'CREATE','sort_order',NULL,'0',NULL),(43,1,'2026-11-10 15:00:25','ACME001','Super Admin','BRANCHES','2',NULL,'CREATE','state_id',NULL,'1',NULL),(44,1,'2026-11-10 15:00:25','ACME001','Super Admin','BRANCHES','2',NULL,'CREATE','timezone',NULL,'Asia/Kolkata',NULL),(45,1,'2026-11-10 15:01:01','ACME001','Super Admin','DEPARTMENTS','2',NULL,'CREATE','code',NULL,'DUM-ENG',NULL),(46,1,'2026-11-10 15:01:01','ACME001','Super Admin','DEPARTMENTS','2',NULL,'CREATE','is_active',NULL,'1',NULL),(47,1,'2026-11-10 15:01:01','ACME001','Super Admin','DEPARTMENTS','2',NULL,'CREATE','name',NULL,'Dummy Engineering',NULL),(48,1,'2026-11-10 15:01:01','ACME001','Super Admin','DEPARTMENTS','2',NULL,'CREATE','sort_order',NULL,'0',NULL),(49,1,'2026-11-10 15:01:22','ACME001','Super Admin','GRADES','2',NULL,'CREATE','code',NULL,'DUM-G1',NULL),(50,1,'2026-11-10 15:01:22','ACME001','Super Admin','GRADES','2',NULL,'CREATE','is_active',NULL,'1',NULL),(51,1,'2026-11-10 15:01:22','ACME001','Super Admin','GRADES','2',NULL,'CREATE','name',NULL,'Dummy Grade L3',NULL),(52,1,'2026-11-10 15:01:22','ACME001','Super Admin','GRADES','2',NULL,'CREATE','sort_order',NULL,'0',NULL),(53,1,'2026-11-10 15:01:41','ACME001','Super Admin','COST_CENTERS','2',NULL,'CREATE','code',NULL,'DUM-CC1',NULL),(54,1,'2026-11-10 15:01:41','ACME001','Super Admin','COST_CENTERS','2',NULL,'CREATE','is_active',NULL,'1',NULL),(55,1,'2026-11-10 15:01:41','ACME001','Super Admin','COST_CENTERS','2',NULL,'CREATE','name',NULL,'Dummy Cost Centre 1',NULL),(56,1,'2026-11-10 15:01:41','ACME001','Super Admin','COST_CENTERS','2',NULL,'CREATE','sort_order',NULL,'0',NULL),(57,1,'2026-11-10 15:11:28','ACME001','Super Admin','SALARY','1','ACM217','CREATE','gross@2026-11-10',NULL,'10000','salarty'),(58,1,'2026-11-10 15:11:46','ACME001','Super Admin','PAYROLL','1',NULL,'CREATE','run',NULL,'2026-10: 0 slips, 0 held, 17 without salary',NULL),(59,1,'2026-11-10 15:11:52','ACME001','Super Admin','PAYROLL','1',NULL,'CREATE','run',NULL,'2026-10: 0 slips, 0 held, 17 without salary',NULL),(60,1,'2026-11-10 15:12:45','ACME001','Super Admin','SALARY','2','ACM205','CREATE','gross@2026-11-10',NULL,'15000','new salary generate'),(61,1,'2026-11-10 15:14:51','ACME001','Super Admin','PAYROLL','1',NULL,'DELETE','run','DRAFT',NULL,NULL),(62,1,'2026-11-10 15:15:00','ACME001','Super Admin','PAYROLL','2',NULL,'CREATE','run',NULL,'2026-10: 0 slips, 0 held, 17 without salary',NULL),(63,1,'2026-11-10 15:15:05','ACME001','Super Admin','PAYROLL','2',NULL,'DELETE','run','DRAFT',NULL,NULL),(64,1,'2026-11-10 15:18:19','ACME001','Super Admin','PAYROLL','3',NULL,'CREATE','run',NULL,'2026-10: 0 slips, 0 held, 17 without salary',NULL),(65,1,'2026-11-10 15:19:05','ACME001','Super Admin','SALARY','3','ACM205','UPDATE','gross@2026-11-10','15000.00','15000','salary check'),(66,1,'2026-11-10 15:19:42','ACME001','Super Admin','SALARY','4','ACM217','UPDATE','gross@2026-11-10','10000.00','10000','test'),(67,1,'2026-11-10 15:21:11','ACME001','Super Admin','ROLE_PERMISSION','PAYROLL_APPROVER',NULL,'CREATE','HR_SETUP',NULL,'granted','apprve'),(68,1,'2026-11-10 15:21:21','ACME001','Super Admin','ROLE_PERMISSION','PAYROLL_APPROVER',NULL,'CREATE','SALARY_EDIT',NULL,'granted','localhost:8082/u/0/hr/payroll.html'),(69,1,'2026-11-10 15:21:25','ACME001','Super Admin','ROLE_PERMISSION','PAYROLL_APPROVER',NULL,'CREATE','PAYROLL_PROCESS',NULL,'granted','localhost:8082/u/0/hr/payroll.html'),(70,1,'2026-11-10 15:29:33','ACME001','Super Admin','SALARY','5','ACM205','CREATE','gross@2026-04-01',NULL,'15000','salary check'),(71,1,'2026-11-10 15:29:58','ACME001','Super Admin','SALARY','6','ACM205','UPDATE','gross@2026-04-01','15000.00','15000','salary check'),(72,1,'2026-11-10 15:30:22','ACME001','Super Admin','SALARY','7','ACM217','CREATE','gross@2026-04-01',NULL,'10000','salary check'),(73,1,'2026-11-10 15:31:13','ACME001','Super Admin','PAYROLL','4',NULL,'CREATE','run',NULL,'2026-11: 2 slips, 0 held, 15 without salary',NULL),(74,1,'2026-11-10 15:35:18','ACME001','Super Admin','PAYROLL','2','ACM217','UPDATE','status',NULL,'HELD','hold'),(75,1,'2026-11-10 15:37:38','ACME001','Super Admin','PAYROLL','2','ACM217','UPDATE','status','HELD','RELEASED','relesase'),(76,1,'2026-11-10 15:39:43','ACME001','Super Admin','SALARY','8','ACM205','CREATE','gross@2026-04-01',NULL,'30000','salaty generate'),(77,1,'2026-11-10 15:39:59','ACME001','Super Admin','PAYROLL','5',NULL,'CREATE','run',NULL,'2026-11: 1 slips, 0 held, 16 without salary',NULL),(78,1,'2026-11-10 15:44:27','ACME001','Super Admin','EMP_ROLE','HR_ADMIN','ACM205','CREATE','role',NULL,'HR_ADMIN','approve'),(79,1,'2026-11-10 15:44:27','ACME001','Super Admin','EMP_ROLE','MANAGER','ACM205','CREATE','role',NULL,'MANAGER','approve'),(80,1,'2026-11-10 15:44:27','ACME001','Super Admin','EMP_ROLE','PAYROLL_APPROVER','ACM205','CREATE','role',NULL,'PAYROLL_APPROVER','approve'),(81,1,'2026-11-10 15:44:27','ACME001','Super Admin','EMP_ROLE','SUPER_ADMIN','ACM205','CREATE','role',NULL,'SUPER_ADMIN','approve'),(82,1,'2026-11-10 15:45:55','ACME001','Super Admin','EMP_ROLE','HR_ADMIN','ACME001','CREATE','role',NULL,'HR_ADMIN','save'),(83,1,'2026-11-10 15:45:55','ACME001','Super Admin','EMP_ROLE','MANAGER','ACME001','CREATE','role',NULL,'MANAGER','save'),(84,1,'2026-11-10 15:45:55','ACME001','Super Admin','EMP_ROLE','PAYROLL_APPROVER','ACME001','CREATE','role',NULL,'PAYROLL_APPROVER','save'),(85,1,'2026-11-10 15:45:55','ACME001','Super Admin','EMP_ROLE','SUPER_ADMIN','ACME001','CREATE','role',NULL,'SUPER_ADMIN','save'),(86,1,'2026-11-10 15:52:26','ACME001','Super Admin','PAYROLL','5',NULL,'UPDATE','status','DRAFT','APPROVED (Super Admin, same person as the maker)','git pull origin claude/peaceful-sagan-zkmf94\r\ngit log --oneline -3'),(87,1,'2026-11-10 15:53:30','ACME001','Super Admin','SALARY','9','ACM217','CREATE','gross@2026-04-01',NULL,'15000','admin salary'),(88,1,'2026-11-10 15:53:55','ACME001','Super Admin','PAYROLL','5',NULL,'UPDATE','status','APPROVED','PAID',NULL),(89,1,'2026-11-10 16:02:13','ACME001','Super Admin','PAYROLL','6',NULL,'CREATE','run',NULL,'2026-10: 2 slips, 0 held, 15 without salary',NULL),(90,1,'2026-11-10 16:02:22','ACME001','Super Admin','PAYROLL','6',NULL,'UPDATE','status','DRAFT','APPROVED (Super Admin, same person as the maker)','git pull origin claude/peaceful-sagan-zkmf94\r\ngit log --oneline -3'),(91,1,'2026-11-10 16:20:19','ACME001','Super Admin','SLIP_DESIGN','1',NULL,'UPDATE','showEmployerContrib','false','true',NULL),(92,1,'2026-11-10 16:24:09','ACME001','Super Admin','PAYROLL','6',NULL,'UPDATE','status','APPROVED','PAID',NULL),(93,1,'2026-11-11 10:29:24','ACME001','Super Admin','SLIP_DESIGN','1',NULL,'UPDATE','showEmployerContrib','true','false',NULL);

/*Table structure for table `hr_branch` */

DROP TABLE IF EXISTS `hr_branch`;

CREATE TABLE `hr_branch` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int unsigned NOT NULL DEFAULT '1',
  `code` varchar(20) NOT NULL,
  `name` varchar(120) NOT NULL,
  `state_id` bigint DEFAULT NULL COMMENT '-> state_master.oid; PT / LWF depend on it',
  `city` varchar(80) DEFAULT NULL,
  `address` varchar(300) DEFAULT NULL,
  `timezone` varchar(40) NOT NULL DEFAULT 'Asia/Kolkata',
  `pt_reg_no` varchar(40) DEFAULT NULL,
  `lwf_reg_no` varchar(40) DEFAULT NULL,
  `sort_order` smallint NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(40) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_hr_branch` (`company_id`,`code`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `hr_branch` */

insert  into `hr_branch`(`id`,`company_id`,`code`,`name`,`state_id`,`city`,`address`,`timezone`,`pt_reg_no`,`lwf_reg_no`,`sort_order`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,1,'GU001','GU001',NULL,NULL,NULL,'Asia/Kolkata',NULL,NULL,0,1,'ACME001','2026-11-10 14:06:26',NULL,NULL),(2,1,'DUM-AMD','Dummy Ahmedabad HQ',1,'Ahmedabad',NULL,'Asia/Kolkata',NULL,NULL,0,1,'ACME001','2026-11-10 15:00:25',NULL,NULL);

/*Table structure for table `hr_company` */

DROP TABLE IF EXISTS `hr_company`;

CREATE TABLE `hr_company` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `legal_name` varchar(150) NOT NULL,
  `trade_name` varchar(150) DEFAULT NULL,
  `pan` varchar(10) DEFAULT NULL,
  `tan` varchar(10) DEFAULT NULL,
  `gstin` varchar(15) DEFAULT NULL,
  `cin` varchar(25) DEFAULT NULL,
  `pf_code` varchar(30) DEFAULT NULL COMMENT 'PF establishment code',
  `esi_code` varchar(30) DEFAULT NULL COMMENT 'ESI employer code',
  `address` varchar(300) DEFAULT NULL,
  `fy_start_month` tinyint NOT NULL DEFAULT '4' COMMENT 'financial year starts in this month (1-12)',
  `leave_year_mode` varchar(12) NOT NULL DEFAULT 'FINANCIAL' COMMENT 'FINANCIAL / CALENDAR / JOINING',
  `payroll_start_day` tinyint NOT NULL DEFAULT '1' COMMENT 'payroll cycle starts on this day of month',
  `timezone` varchar(40) NOT NULL DEFAULT 'Asia/Kolkata',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(40) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='legal entity (more than one can live in one tenant DB)';

/*Data for the table `hr_company` */

insert  into `hr_company`(`id`,`legal_name`,`trade_name`,`pan`,`tan`,`gstin`,`cin`,`pf_code`,`esi_code`,`address`,`fy_start_month`,`leave_year_mode`,`payroll_start_day`,`timezone`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,'Optinfocom Private Limited','Optinfocom Private Limited','ABCDE1234F',NULL,NULL,NULL,NULL,NULL,NULL,4,'FINANCIAL',1,'Asia/Kolkata',1,NULL,'2026-11-10 13:59:34','ACME001','2026-11-10 14:05:46');

/*Table structure for table `hr_cost_center` */

DROP TABLE IF EXISTS `hr_cost_center`;

CREATE TABLE `hr_cost_center` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int unsigned NOT NULL DEFAULT '1',
  `code` varchar(20) NOT NULL,
  `name` varchar(120) NOT NULL,
  `sort_order` smallint NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(40) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_hr_cost_center` (`company_id`,`code`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `hr_cost_center` */

insert  into `hr_cost_center`(`id`,`company_id`,`code`,`name`,`sort_order`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,1,'GU004','GU004',3,1,'ACME001','2026-11-10 14:07:29',NULL,NULL),(2,1,'DUM-CC1','Dummy Cost Centre 1',0,1,'ACME001','2026-11-10 15:01:41',NULL,NULL);

/*Table structure for table `hr_department` */

DROP TABLE IF EXISTS `hr_department`;

CREATE TABLE `hr_department` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int unsigned NOT NULL DEFAULT '1',
  `code` varchar(20) NOT NULL,
  `name` varchar(120) NOT NULL,
  `sort_order` smallint NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(40) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_hr_department` (`company_id`,`code`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `hr_department` */

insert  into `hr_department`(`id`,`company_id`,`code`,`name`,`sort_order`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,1,'GU002','GU002',1,1,'ACME001','2026-11-10 14:06:38',NULL,NULL),(2,1,'DUM-ENG','Dummy Engineering',0,1,'ACME001','2026-11-10 15:01:01',NULL,NULL);

/*Table structure for table `hr_emp_employment` */

DROP TABLE IF EXISTS `hr_emp_employment`;

CREATE TABLE `hr_emp_employment` (
  `emp_id` varchar(40) NOT NULL COMMENT '-> emp_detail.emp_id',
  `company_id` int unsigned NOT NULL DEFAULT '1',
  `branch_id` int unsigned DEFAULT NULL,
  `department_id` int unsigned DEFAULT NULL,
  `grade_id` int unsigned DEFAULT NULL,
  `cost_center_id` int unsigned DEFAULT NULL,
  `employee_type_id` int unsigned DEFAULT NULL,
  `second_manager_id` varchar(40) DEFAULT NULL COMMENT 'optional second-level approver',
  `probation_months` tinyint DEFAULT NULL,
  `probation_end_date` date DEFAULT NULL,
  `notice_days` smallint DEFAULT NULL,
  `tax_regime` varchar(4) NOT NULL DEFAULT 'NEW' COMMENT 'NEW / OLD',
  `is_disabled` tinyint(1) NOT NULL DEFAULT '0',
  `pf_member_since` date DEFAULT NULL,
  `prev_pf_member` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'was a PF member before this company (affects the EPS / ceiling rule)',
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(40) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`emp_id`),
  KEY `ix_hr_emp_branch` (`branch_id`),
  KEY `ix_hr_emp_dept` (`department_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='HR facts of an employee; the person stays in emp_detail';

/*Data for the table `hr_emp_employment` */

/*Table structure for table `hr_emp_role` */

DROP TABLE IF EXISTS `hr_emp_role`;

CREATE TABLE `hr_emp_role` (
  `emp_id` varchar(40) NOT NULL,
  `role_id` int unsigned NOT NULL,
  `granted_by` varchar(40) DEFAULT NULL,
  `granted_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`emp_id`,`role_id`),
  KEY `fk_hrer_role` (`role_id`),
  CONSTRAINT `fk_hrer_role` FOREIGN KEY (`role_id`) REFERENCES `hr_role` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `hr_emp_role` */

insert  into `hr_emp_role`(`emp_id`,`role_id`,`granted_by`,`granted_at`) values ('ACM205',1,'ACME001','2026-11-10 15:44:27'),('ACM205',2,'ACME001','2026-11-10 15:44:27'),('ACM205',3,'ACME001','2026-11-10 15:44:27'),('ACM205',4,'ACME001','2026-11-10 15:44:27'),('ACME001',1,'ACME001','2026-11-10 15:45:55'),('ACME001',2,'ACME001','2026-11-10 15:45:55'),('ACME001',3,'ACME001','2026-11-10 15:45:55'),('ACME001',4,'ACME001','2026-11-10 15:45:55');

/*Table structure for table `hr_emp_salary` */

DROP TABLE IF EXISTS `hr_emp_salary`;

CREATE TABLE `hr_emp_salary` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int unsigned NOT NULL DEFAULT '1',
  `emp_id` varchar(40) NOT NULL,
  `effective_from` date NOT NULL,
  `effective_to` date DEFAULT NULL,
  `gross_monthly` decimal(12,2) NOT NULL,
  `remarks` varchar(200) DEFAULT NULL,
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_hr_es_emp` (`emp_id`,`effective_from`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='salary revisions of an employee (effective dated; the one valid in the payroll month is used)';

/*Data for the table `hr_emp_salary` */

insert  into `hr_emp_salary`(`id`,`company_id`,`emp_id`,`effective_from`,`effective_to`,`gross_monthly`,`remarks`,`created_by`,`created_at`) values (8,1,'ACM205','2026-04-01',NULL,'30000.00','salaty generate','ACME001','2026-11-10 15:39:43'),(9,1,'ACM217','2026-04-01',NULL,'15000.00','admin salary','ACME001','2026-11-10 15:53:30');

/*Table structure for table `hr_emp_salary_head` */

DROP TABLE IF EXISTS `hr_emp_salary_head`;

CREATE TABLE `hr_emp_salary_head` (
  `salary_id` bigint unsigned NOT NULL,
  `head_id` int unsigned NOT NULL,
  `head_value` decimal(12,4) NOT NULL DEFAULT '0.0000' COMMENT 'rupees (FIXED) or percent (PERCENT)',
  PRIMARY KEY (`salary_id`,`head_id`),
  KEY `fk_hr_esh_head` (`head_id`),
  CONSTRAINT `fk_hr_esh_head` FOREIGN KEY (`head_id`) REFERENCES `hr_salary_head` (`id`),
  CONSTRAINT `fk_hr_esh_sal` FOREIGN KEY (`salary_id`) REFERENCES `hr_emp_salary` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `hr_emp_salary_head` */

insert  into `hr_emp_salary_head`(`salary_id`,`head_id`,`head_value`) values (8,1,'50.0000'),(8,2,'40.0000'),(8,3,'1600.0000'),(8,4,'0.0000'),(8,5,'200.0000'),(9,1,'50.0000'),(9,2,'40.0000'),(9,3,'1600.0000'),(9,4,'0.0000'),(9,5,'200.0000');

/*Table structure for table `hr_employee_type` */

DROP TABLE IF EXISTS `hr_employee_type`;

CREATE TABLE `hr_employee_type` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int unsigned NOT NULL DEFAULT '1',
  `code` varchar(20) NOT NULL,
  `name` varchar(120) NOT NULL,
  `pf_applicable` tinyint(1) NOT NULL DEFAULT '1',
  `esi_applicable` tinyint(1) NOT NULL DEFAULT '1',
  `leave_applicable` tinyint(1) NOT NULL DEFAULT '1',
  `compoff_applicable` tinyint(1) NOT NULL DEFAULT '1',
  `probation_applicable` tinyint(1) NOT NULL DEFAULT '0',
  `bonus_applicable` tinyint(1) NOT NULL DEFAULT '1',
  `gratuity_applicable` tinyint(1) NOT NULL DEFAULT '1',
  `sort_order` smallint NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(40) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_hr_emptype` (`company_id`,`code`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `hr_employee_type` */

insert  into `hr_employee_type`(`id`,`company_id`,`code`,`name`,`pf_applicable`,`esi_applicable`,`leave_applicable`,`compoff_applicable`,`probation_applicable`,`bonus_applicable`,`gratuity_applicable`,`sort_order`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,1,'PERM','Permanent',1,1,1,1,0,1,1,1,1,NULL,'2026-11-10 13:59:47',NULL,NULL),(2,1,'PROB','Probation',1,1,1,0,1,1,0,2,1,NULL,'2026-11-10 13:59:47',NULL,NULL),(3,1,'CONTRACT','Contract',1,1,0,0,0,0,0,3,1,NULL,'2026-11-10 13:59:47',NULL,NULL),(4,1,'FIXED','Fixed-term',1,1,1,1,0,1,0,4,1,NULL,'2026-11-10 13:59:47',NULL,NULL),(5,1,'INTERN','Intern',0,0,0,0,0,0,0,5,1,NULL,'2026-11-10 13:59:47',NULL,NULL),(6,1,'CONSULT','Consultant',0,0,0,0,0,0,0,6,1,NULL,'2026-11-10 13:59:47',NULL,NULL),(7,1,'GU006','GU006',1,1,1,1,1,1,1,5,1,'ACME001','2026-11-10 14:07:55',NULL,NULL);

/*Table structure for table `hr_grade` */

DROP TABLE IF EXISTS `hr_grade`;

CREATE TABLE `hr_grade` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int unsigned NOT NULL DEFAULT '1',
  `code` varchar(20) NOT NULL,
  `name` varchar(120) NOT NULL,
  `sort_order` smallint NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(40) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_hr_grade` (`company_id`,`code`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `hr_grade` */

insert  into `hr_grade`(`id`,`company_id`,`code`,`name`,`sort_order`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,1,'GU003','GU003',2,1,'ACME001','2026-11-10 14:07:18',NULL,NULL),(2,1,'DUM-G1','Dummy Grade L3',0,1,'ACME001','2026-11-10 15:01:22',NULL,NULL);

/*Table structure for table `hr_leave_adjustment` */

DROP TABLE IF EXISTS `hr_leave_adjustment`;

CREATE TABLE `hr_leave_adjustment` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(40) NOT NULL,
  `leave_type_id` int unsigned NOT NULL,
  `leave_year` smallint NOT NULL COMMENT 'year in which the leave year starts',
  `days` decimal(6,2) NOT NULL COMMENT '+ credit / - debit',
  `reason` varchar(200) NOT NULL,
  `by_emp_id` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_hr_ladj` (`emp_id`,`leave_type_id`,`leave_year`),
  KEY `fk_hr_ladj_type` (`leave_type_id`),
  CONSTRAINT `fk_hr_ladj_type` FOREIGN KEY (`leave_type_id`) REFERENCES `hr_leave_type` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='manual balance corrections (opening balance, encashment, grants)';

/*Data for the table `hr_leave_adjustment` */

/*Table structure for table `hr_leave_application` */

DROP TABLE IF EXISTS `hr_leave_application`;

CREATE TABLE `hr_leave_application` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int unsigned NOT NULL DEFAULT '1',
  `emp_id` varchar(40) NOT NULL,
  `leave_type_id` int unsigned NOT NULL,
  `from_date` date NOT NULL,
  `to_date` date NOT NULL,
  `day_part` varchar(8) NOT NULL DEFAULT 'FULL' COMMENT 'FULL / FIRST / SECOND (half day)',
  `days` decimal(6,2) NOT NULL,
  `lwp_days` decimal(6,2) NOT NULL DEFAULT '0.00' COMMENT 'part of days that is unpaid because the balance ran out',
  `reason` varchar(300) DEFAULT NULL,
  `status` varchar(10) NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING / APPROVED / REJECTED / CANCELLED',
  `source` varchar(6) NOT NULL DEFAULT 'WEB' COMMENT 'DCR / WEB',
  `dcr_id` bigint unsigned DEFAULT NULL,
  `applied_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `decided_by` varchar(40) DEFAULT NULL,
  `decided_at` datetime DEFAULT NULL,
  `decision_remarks` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_hr_la_emp` (`emp_id`,`from_date`),
  KEY `ix_hr_la_status` (`status`,`from_date`),
  KEY `fk_hr_la_type` (`leave_type_id`),
  CONSTRAINT `fk_hr_la_type` FOREIGN KEY (`leave_type_id`) REFERENCES `hr_leave_type` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `hr_leave_application` */

insert  into `hr_leave_application`(`id`,`company_id`,`emp_id`,`leave_type_id`,`from_date`,`to_date`,`day_part`,`days`,`lwp_days`,`reason`,`status`,`source`,`dcr_id`,`applied_at`,`decided_by`,`decided_at`,`decision_remarks`) values (1,1,'ACME001',1,'2026-11-10','2026-11-12','FULL','3.00','0.00','due to testing','PENDING','DCR',5,'2026-11-10 14:41:02',NULL,NULL,NULL),(2,1,'ACM205',1,'2026-11-10','2026-11-11','FULL','2.00','0.00','Testing','APPROVED','DCR',6,'2026-11-10 14:42:24','ACME001','2026-11-10 14:42:54',NULL),(3,1,'ACM205',2,'2026-11-12','2026-11-14','FULL','2.00','0.00','Testing','APPROVED','WEB',NULL,'2026-11-10 14:44:18','ACME001','2026-11-10 14:44:58',NULL);

/*Table structure for table `hr_leave_type` */

DROP TABLE IF EXISTS `hr_leave_type`;

CREATE TABLE `hr_leave_type` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int unsigned NOT NULL DEFAULT '1',
  `code` varchar(12) NOT NULL,
  `name` varchar(80) NOT NULL,
  `is_paid` tinyint(1) NOT NULL DEFAULT '1',
  `annual_quota` decimal(6,2) NOT NULL DEFAULT '0.00' COMMENT 'days per leave year',
  `accrual` varchar(8) NOT NULL DEFAULT 'UPFRONT' COMMENT 'UPFRONT = whole quota at year start, MONTHLY = quota/12 each month',
  `carry_forward_max` decimal(6,2) NOT NULL DEFAULT '0.00' COMMENT 'unused days carried to next year, at most this many',
  `allow_half_day` tinyint(1) NOT NULL DEFAULT '1',
  `max_consecutive` smallint NOT NULL DEFAULT '0' COMMENT '0 = no limit (calendar days of one application)',
  `max_per_month` decimal(6,2) NOT NULL DEFAULT '0.00' COMMENT '0 = no limit',
  `min_notice_days` smallint NOT NULL DEFAULT '0' COMMENT 'apply at least this many days before the first day',
  `backdate_days` smallint NOT NULL DEFAULT '0' COMMENT 'may apply for a day up to this many days back',
  `future_days` smallint NOT NULL DEFAULT '0' COMMENT '0 = no limit on how far ahead',
  `requires_reason` tinyint(1) NOT NULL DEFAULT '1',
  `sandwich` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'weekly offs / holidays between leave days are counted as leave',
  `allow_negative` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'balance may run out: the shortfall becomes loss-of-pay days (always on for LWP)',
  `auto_approve` tinyint(1) NOT NULL DEFAULT '0',
  `min_service_months` smallint NOT NULL DEFAULT '0' COMMENT 'eligible after this many months of service',
  `sort_order` smallint NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(40) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_hr_leave_type` (`company_id`,`code`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='leave master = the policy of each leave type';

/*Data for the table `hr_leave_type` */

insert  into `hr_leave_type`(`id`,`company_id`,`code`,`name`,`is_paid`,`annual_quota`,`accrual`,`carry_forward_max`,`allow_half_day`,`max_consecutive`,`max_per_month`,`min_notice_days`,`backdate_days`,`future_days`,`requires_reason`,`sandwich`,`allow_negative`,`auto_approve`,`min_service_months`,`sort_order`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,1,'CL','Casual Leave',1,'12.00','MONTHLY','0.00',1,3,'3.00',0,7,0,1,0,0,0,0,1,1,NULL,'2026-11-10 14:30:54',NULL,NULL),(2,1,'SL','Sick Leave',1,'12.00','UPFRONT','0.00',1,0,'0.00',0,7,0,1,0,0,0,0,2,1,NULL,'2026-11-10 14:30:54',NULL,NULL),(3,1,'PL','Privilege Leave',1,'18.00','MONTHLY','30.00',0,0,'0.00',7,0,0,1,0,0,0,6,3,1,NULL,'2026-11-10 14:30:54',NULL,NULL),(4,1,'LWP','Leave Without Pay',0,'0.00','UPFRONT','0.00',1,0,'0.00',0,7,0,1,0,1,0,0,4,1,NULL,'2026-11-10 14:30:54',NULL,NULL);

/*Table structure for table `hr_payroll_run` */

DROP TABLE IF EXISTS `hr_payroll_run`;

CREATE TABLE `hr_payroll_run` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int unsigned NOT NULL DEFAULT '1',
  `period_year` smallint NOT NULL,
  `period_month` tinyint NOT NULL,
  `status` varchar(10) NOT NULL DEFAULT 'DRAFT' COMMENT 'DRAFT / APPROVED / PAID',
  `generated_by` varchar(40) DEFAULT NULL,
  `generated_at` datetime DEFAULT NULL,
  `approved_by` varchar(40) DEFAULT NULL,
  `approved_at` datetime DEFAULT NULL,
  `paid_at` datetime DEFAULT NULL,
  `remarks` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_hr_run` (`company_id`,`period_year`,`period_month`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `hr_payroll_run` */

insert  into `hr_payroll_run`(`id`,`company_id`,`period_year`,`period_month`,`status`,`generated_by`,`generated_at`,`approved_by`,`approved_at`,`paid_at`,`remarks`) values (5,1,2026,11,'PAID','ACME001','2026-11-10 15:39:59','ACME001','2026-11-10 15:52:26','2026-11-10 15:53:55',NULL),(6,1,2026,10,'PAID','ACME001','2026-11-10 16:02:13','ACME001','2026-11-10 16:02:22','2026-11-10 16:24:09',NULL);

/*Table structure for table `hr_payslip` */

DROP TABLE IF EXISTS `hr_payslip`;

CREATE TABLE `hr_payslip` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `run_id` bigint unsigned NOT NULL,
  `emp_id` varchar(40) NOT NULL,
  `generated_by` varchar(40) DEFAULT NULL,
  `salary_id` bigint unsigned DEFAULT NULL,
  `days_in_month` tinyint NOT NULL,
  `lop_days` decimal(6,2) NOT NULL DEFAULT '0.00',
  `paid_days` decimal(6,2) NOT NULL,
  `lop_note` varchar(200) DEFAULT NULL,
  `gross_earnings` decimal(12,2) NOT NULL,
  `total_deductions` decimal(12,2) NOT NULL,
  `net_pay` decimal(12,2) NOT NULL,
  `employer_cost` decimal(12,2) NOT NULL,
  `pf_wage` decimal(12,2) NOT NULL DEFAULT '0.00',
  `esi_wage` decimal(12,2) NOT NULL DEFAULT '0.00',
  `status` varchar(10) NOT NULL DEFAULT 'GENERATED' COMMENT 'GENERATED / HELD / RELEASED',
  `hold_reason` varchar(200) DEFAULT NULL,
  `released_by` varchar(40) DEFAULT NULL,
  `released_at` datetime DEFAULT NULL,
  `approved_by` varchar(40) DEFAULT NULL,
  `approved_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_hr_slip` (`run_id`,`emp_id`),
  KEY `ix_hr_slip_emp` (`emp_id`),
  CONSTRAINT `fk_hr_slip_run` FOREIGN KEY (`run_id`) REFERENCES `hr_payroll_run` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `hr_payslip` */

insert  into `hr_payslip`(`id`,`run_id`,`emp_id`,`generated_by`,`salary_id`,`days_in_month`,`lop_days`,`paid_days`,`lop_note`,`gross_earnings`,`total_deductions`,`net_pay`,`employer_cost`,`pf_wage`,`esi_wage`,`status`,`hold_reason`,`released_by`,`released_at`,`approved_by`,`approved_at`) values (3,5,'ACM205','ACME001',8,30,'0.00','30.00',NULL,'30000.00','2000.00','28000.00','33349.50','15000.00','30000.00','GENERATED',NULL,NULL,NULL,'ACME001','2026-11-10 15:52:26'),(4,6,'ACM205','ACME001',8,31,'6.00','25.00',NULL,'24193.54','1651.61','22541.93','25766.11','12096.77','24193.54','GENERATED',NULL,NULL,NULL,'ACME001','2026-11-10 16:02:22'),(5,6,'ACM217','ACME001',9,31,'0.00','31.00',NULL,'15000.00','1213.00','13787.00','16463.00','7500.00','15000.00','GENERATED',NULL,NULL,NULL,'ACME001','2026-11-10 16:02:22');

/*Table structure for table `hr_payslip_line` */

DROP TABLE IF EXISTS `hr_payslip_line`;

CREATE TABLE `hr_payslip_line` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `payslip_id` bigint unsigned NOT NULL,
  `head_code` varchar(20) NOT NULL,
  `head_name` varchar(80) NOT NULL,
  `line_type` varchar(10) NOT NULL COMMENT 'EARNING / DEDUCTION / EMPLOYER',
  `amount` decimal(12,2) NOT NULL,
  `sort_order` smallint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `ix_hr_pl` (`payslip_id`),
  CONSTRAINT `fk_hr_pl_slip` FOREIGN KEY (`payslip_id`) REFERENCES `hr_payslip` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=57 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='the computed lines are kept as they were: an old payslip never changes when a head or a rate changes later';

/*Data for the table `hr_payslip_line` */

insert  into `hr_payslip_line`(`id`,`payslip_id`,`head_code`,`head_name`,`line_type`,`amount`,`sort_order`) values (25,3,'BASIC','Basic','EARNING','15000.00',1),(26,3,'HRA','House Rent Allowance','EARNING','6000.00',2),(27,3,'CONV','Conveyance','EARNING','1600.00',3),(28,3,'SPECIAL','Special Allowance','EARNING','7400.00',4),(29,3,'PT','Professional Tax','DEDUCTION','200.00',10),(30,3,'PF_EE','Provident Fund (employee)','DEDUCTION','1800.00',900),(31,3,'PF_ER_EPF','PF employer - EPF','EMPLOYER','1950.00',910),(32,3,'PF_ER_EPS','PF employer - EPS','EMPLOYER','1249.50',911),(33,3,'PF_EDLI','EDLI','EMPLOYER','75.00',912),(34,3,'PF_ADMIN','PF admin charges','EMPLOYER','75.00',913),(35,4,'BASIC','Basic','EARNING','12096.77',1),(36,4,'HRA','House Rent Allowance','EARNING','4838.71',2),(37,4,'CONV','Conveyance','EARNING','1290.32',3),(38,4,'SPECIAL','Special Allowance','EARNING','5967.74',4),(39,4,'PT','Professional Tax','DEDUCTION','200.00',10),(40,4,'PF_EE','Provident Fund (employee)','DEDUCTION','1451.61',900),(41,4,'PF_ER_EPF','PF employer - EPF','EMPLOYER','443.95',910),(42,4,'PF_ER_EPS','PF employer - EPS','EMPLOYER','1007.66',911),(43,4,'PF_EDLI','EDLI','EMPLOYER','60.48',912),(44,4,'PF_ADMIN','PF admin charges','EMPLOYER','60.48',913),(45,5,'BASIC','Basic','EARNING','7500.00',1),(46,5,'HRA','House Rent Allowance','EARNING','3000.00',2),(47,5,'CONV','Conveyance','EARNING','1600.00',3),(48,5,'SPECIAL','Special Allowance','EARNING','2900.00',4),(49,5,'PT','Professional Tax','DEDUCTION','200.00',10),(50,5,'PF_EE','Provident Fund (employee)','DEDUCTION','900.00',900),(51,5,'ESI_EE','ESI (employee)','DEDUCTION','113.00',920),(52,5,'PF_ER_EPF','PF employer - EPF','EMPLOYER','275.25',910),(53,5,'PF_ER_EPS','PF employer - EPS','EMPLOYER','624.75',911),(54,5,'PF_EDLI','EDLI','EMPLOYER','37.50',912),(55,5,'PF_ADMIN','PF admin charges','EMPLOYER','37.50',913),(56,5,'ESI_ER','ESI employer','EMPLOYER','488.00',921);

/*Table structure for table `hr_permission_def` */

DROP TABLE IF EXISTS `hr_permission_def`;

CREATE TABLE `hr_permission_def` (
  `code` varchar(40) NOT NULL,
  `name` varchar(120) NOT NULL,
  `module` varchar(30) NOT NULL,
  `sort_order` smallint NOT NULL DEFAULT '0',
  PRIMARY KEY (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `hr_permission_def` */

insert  into `hr_permission_def`(`code`,`name`,`module`,`sort_order`) values ('ATTENDANCE_ADMIN','Attendance corrections and lock','ATTENDANCE',20),('HR_AUDIT_VIEW','View the audit log','ACCESS',7),('HR_EMPLOYEE_EDIT','Edit HR details of employees','EMPLOYEE',4),('HR_EMPLOYEE_VIEW','View HR details of employees','EMPLOYEE',5),('HR_ROLES','Assign roles and edit the permission matrix','ACCESS',6),('HR_SETTINGS','Change effective-dated settings','SETUP',2),('HR_SETTINGS_VIEW','View settings and their history','SETUP',3),('HR_SETUP','Company, branch, department, grade, cost centre, employee type','SETUP',1),('LEAVE_ADMIN','Leave set-up, balances, adjustments','LEAVE',12),('LEAVE_APPLY','Apply for leave','LEAVE',10),('LEAVE_APPROVE','Approve leave of the team','LEAVE',11),('PAYROLL_APPROVE','Approve payroll runs','PAYROLL',33),('PAYROLL_PROCESS','Create and process payroll runs','PAYROLL',32),('PAYROLL_REPORTS','Payroll reports and statutory files','PAYROLL',34),('SALARY_EDIT','Salary structure and employee salary','PAYROLL',30),('SALARY_VIEW','View salary','PAYROLL',31),('SELF_SERVICE','Employee self-service portal','SELF',40);

/*Table structure for table `hr_role` */

DROP TABLE IF EXISTS `hr_role`;

CREATE TABLE `hr_role` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(30) NOT NULL,
  `name` varchar(80) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `is_system` tinyint(1) NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_hr_role` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `hr_role` */

insert  into `hr_role`(`id`,`code`,`name`,`description`,`is_system`,`is_active`) values (1,'SUPER_ADMIN','Super Admin','Everything, including role assignment',1,1),(2,'HR_ADMIN','HR Admin','Company set-up, employees, leave, attendance, salary set-up',1,1),(3,'PAYROLL_APPROVER','Payroll Approver','Approves payroll runs (maker-checker: cannot approve a run they processed)',1,1),(4,'MANAGER','Manager','Approves the team\'s leave / attendance, sees the team',1,1),(5,'EMPLOYEE','Employee','Own profile, leave, payslips',1,1);

/*Table structure for table `hr_role_permission` */

DROP TABLE IF EXISTS `hr_role_permission`;

CREATE TABLE `hr_role_permission` (
  `role_id` int unsigned NOT NULL,
  `permission_code` varchar(40) NOT NULL,
  PRIMARY KEY (`role_id`,`permission_code`),
  CONSTRAINT `fk_hrrp_role` FOREIGN KEY (`role_id`) REFERENCES `hr_role` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `hr_role_permission` */

insert  into `hr_role_permission`(`role_id`,`permission_code`) values (2,'ATTENDANCE_ADMIN'),(2,'HR_AUDIT_VIEW'),(2,'HR_EMPLOYEE_EDIT'),(2,'HR_EMPLOYEE_VIEW'),(2,'HR_SETTINGS'),(2,'HR_SETTINGS_VIEW'),(2,'HR_SETUP'),(2,'LEAVE_ADMIN'),(2,'LEAVE_APPLY'),(2,'LEAVE_APPROVE'),(2,'PAYROLL_PROCESS'),(2,'PAYROLL_REPORTS'),(2,'SALARY_EDIT'),(2,'SALARY_VIEW'),(2,'SELF_SERVICE'),(3,'HR_AUDIT_VIEW'),(3,'HR_SETTINGS_VIEW'),(3,'HR_SETUP'),(3,'PAYROLL_APPROVE'),(3,'PAYROLL_PROCESS'),(3,'PAYROLL_REPORTS'),(3,'SALARY_EDIT'),(3,'SALARY_VIEW'),(4,'HR_EMPLOYEE_VIEW'),(4,'LEAVE_APPLY'),(4,'LEAVE_APPROVE'),(4,'SELF_SERVICE'),(5,'LEAVE_APPLY'),(5,'SELF_SERVICE');

/*Table structure for table `hr_salary_head` */

DROP TABLE IF EXISTS `hr_salary_head`;

CREATE TABLE `hr_salary_head` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int unsigned NOT NULL DEFAULT '1',
  `code` varchar(20) NOT NULL,
  `name` varchar(80) NOT NULL,
  `head_type` varchar(10) NOT NULL COMMENT 'EARNING / DEDUCTION',
  `calc_type` varchar(8) NOT NULL DEFAULT 'FIXED' COMMENT 'FIXED amount / PERCENT of a base / BALANCE (earning that fills the rest of the gross)',
  `calc_base` varchar(20) DEFAULT NULL COMMENT 'PERCENT: GROSS or the code of an earlier earning head',
  `default_value` decimal(12,2) NOT NULL DEFAULT '0.00' COMMENT 'suggested value when a salary is set up',
  `prorata` tinyint(1) NOT NULL DEFAULT '1' COMMENT 'reduced for loss-of-pay days',
  `pf_wage` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'counts in the PF wage',
  `esi_wage` tinyint(1) NOT NULL DEFAULT '1' COMMENT 'counts in the ESI wage',
  `taxable` tinyint(1) NOT NULL DEFAULT '1',
  `show_in_slip` tinyint(1) NOT NULL DEFAULT '1',
  `sort_order` smallint NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(40) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_hr_head` (`company_id`,`code`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='salary head master (earnings and deductions); PF / ESI are worked out by the engine from settings';

/*Data for the table `hr_salary_head` */

insert  into `hr_salary_head`(`id`,`company_id`,`code`,`name`,`head_type`,`calc_type`,`calc_base`,`default_value`,`prorata`,`pf_wage`,`esi_wage`,`taxable`,`show_in_slip`,`sort_order`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,1,'BASIC','Basic','EARNING','PERCENT','GROSS','50.00',1,1,1,1,1,1,1,NULL,'2026-11-10 15:05:17',NULL,NULL),(2,1,'HRA','House Rent Allowance','EARNING','PERCENT','BASIC','40.00',1,0,1,1,1,2,1,NULL,'2026-11-10 15:05:17',NULL,NULL),(3,1,'CONV','Conveyance','EARNING','FIXED',NULL,'1600.00',1,0,1,1,1,3,1,NULL,'2026-11-10 15:05:17',NULL,NULL),(4,1,'SPECIAL','Special Allowance','EARNING','BALANCE',NULL,'0.00',1,0,1,1,1,4,1,NULL,'2026-11-10 15:05:17',NULL,NULL),(5,1,'PT','Professional Tax','DEDUCTION','FIXED',NULL,'200.00',0,0,0,0,1,10,1,NULL,'2026-11-10 15:05:17',NULL,NULL);

/*Table structure for table `hr_salary_hold` */

DROP TABLE IF EXISTS `hr_salary_hold`;

CREATE TABLE `hr_salary_hold` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int unsigned NOT NULL DEFAULT '1',
  `from_period` int NOT NULL COMMENT 'YYYYMM the hold starts',
  `to_period` int DEFAULT NULL COMMENT 'YYYYMM it ends (empty = until released)',
  `reason` varchar(200) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `released_by` varchar(40) DEFAULT NULL,
  `released_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_hr_hold` (`is_active`,`from_period`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='hold the salary of the chosen states / HQs / designations / employees';

/*Data for the table `hr_salary_hold` */

/*Table structure for table `hr_salary_hold_target` */

DROP TABLE IF EXISTS `hr_salary_hold_target`;

CREATE TABLE `hr_salary_hold_target` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hold_id` bigint unsigned NOT NULL,
  `target_type` varchar(12) NOT NULL COMMENT 'STATE / HQ / DESIGNATION / EMP',
  `target_value` varchar(40) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_hr_ht` (`hold_id`,`target_type`,`target_value`),
  CONSTRAINT `fk_hr_ht_hold` FOREIGN KEY (`hold_id`) REFERENCES `hr_salary_hold` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `hr_salary_hold_target` */

/*Table structure for table `hr_setting` */

DROP TABLE IF EXISTS `hr_setting`;

CREATE TABLE `hr_setting` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int unsigned NOT NULL DEFAULT '1',
  `setting_key` varchar(60) NOT NULL,
  `scope_type` varchar(10) NOT NULL DEFAULT 'COMPANY' COMMENT 'COMPANY / STATE / BRANCH',
  `scope_id` int NOT NULL DEFAULT '0' COMMENT '0 = whole company',
  `value_text` varchar(2000) NOT NULL,
  `effective_from` date NOT NULL,
  `effective_to` date DEFAULT NULL,
  `source` varchar(10) NOT NULL DEFAULT 'USER' COMMENT 'BRIEF = seeded default from the requirements, to be verified; USER = entered here',
  `reason` varchar(300) DEFAULT NULL,
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_hr_setting` (`company_id`,`setting_key`,`scope_type`,`scope_id`,`effective_from`),
  KEY `fk_hrs_def` (`setting_key`),
  CONSTRAINT `fk_hrs_def` FOREIGN KEY (`setting_key`) REFERENCES `hr_setting_def` (`setting_key`)
) ENGINE=InnoDB AUTO_INCREMENT=35 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='effective-dated values; the row valid on a date with the latest effective_from wins';

/*Data for the table `hr_setting` */

insert  into `hr_setting`(`id`,`company_id`,`setting_key`,`scope_type`,`scope_id`,`value_text`,`effective_from`,`effective_to`,`source`,`reason`,`created_by`,`created_at`) values (1,1,'MONEY_ROUNDING','COMPANY',0,'NEAREST','2000-04-01',NULL,'BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(2,1,'MAKER_CHECKER_ON','COMPANY',0,'true','2000-04-01',NULL,'BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(3,1,'PROBATION_MONTHS','COMPANY',0,'6','2000-04-01',NULL,'BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(4,1,'NOTICE_DAYS','COMPANY',0,'30','2000-04-01',NULL,'BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(5,1,'PF_WAGE_CEILING','COMPANY',0,'15000','2000-04-01','2026-09-16','BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(6,1,'PF_WAGE_CEILING','COMPANY',0,'25000','2026-09-17',NULL,'BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(7,1,'PF_EMPLOYEE_RATE','COMPANY',0,'12','2000-04-01',NULL,'BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(8,1,'PF_EMPLOYER_EPF_RATE','COMPANY',0,'3.67','2000-04-01','2026-11-09','BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(9,1,'PF_EMPLOYER_EPS_RATE','COMPANY',0,'8.33','2000-04-01',NULL,'BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(10,1,'PF_EDLI_RATE','COMPANY',0,'0.5','2000-04-01',NULL,'BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(11,1,'PF_ADMIN_RATE','COMPANY',0,'0.5','2000-04-01',NULL,'BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(12,1,'ESI_WAGE_LIMIT','COMPANY',0,'21000','2000-04-01',NULL,'BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(13,1,'ESI_WAGE_LIMIT_DISABLED','COMPANY',0,'25000','2000-04-01',NULL,'BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(14,1,'ESI_EMPLOYEE_RATE','COMPANY',0,'0.75','2000-04-01',NULL,'BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(15,1,'ESI_EMPLOYER_RATE','COMPANY',0,'3.25','2000-04-01',NULL,'BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(16,1,'PT_ANNUAL_CAP','COMPANY',0,'2500','2000-04-01',NULL,'BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(17,1,'WAGE_RULE_MIN_PERCENT','COMPANY',0,'50','2025-11-21',NULL,'BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(18,1,'WAGE_RULE_MODE','COMPANY',0,'WARN','2025-11-21',NULL,'BRIEF','Seeded default from the requirements - verify with a CA',NULL,'2026-11-10 13:59:57'),(32,1,'PF_EMPLOYER_EPF_RATE','COMPANY',0,'13','2026-11-10',NULL,'USER','ok','ACME001','2026-11-10 14:09:41'),(33,1,'ATTENDANCE_FROM_DCR','COMPANY',0,'true','2000-04-01',NULL,'USER','Default: attendance from the DCR',NULL,'2026-11-10 16:17:35'),(34,1,'PAYROLL_REQUIRES_DCR','COMPANY',0,'true','2000-04-01',NULL,'USER','Default: attendance from the DCR',NULL,'2026-11-10 16:17:35');

/*Table structure for table `hr_setting_def` */

DROP TABLE IF EXISTS `hr_setting_def`;

CREATE TABLE `hr_setting_def` (
  `setting_key` varchar(60) NOT NULL,
  `grp` varchar(30) NOT NULL,
  `label` varchar(160) NOT NULL,
  `help_text` varchar(400) DEFAULT NULL,
  `value_type` varchar(8) NOT NULL COMMENT 'INT / DECIMAL / BOOL / STRING / ENUM / JSON',
  `unit` varchar(12) DEFAULT NULL,
  `min_value` varchar(20) DEFAULT NULL,
  `max_value` varchar(20) DEFAULT NULL,
  `enum_values` varchar(200) DEFAULT NULL,
  `sort_order` smallint NOT NULL DEFAULT '0',
  PRIMARY KEY (`setting_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='catalogue of every setting the HR engine reads';

/*Data for the table `hr_setting_def` */

insert  into `hr_setting_def`(`setting_key`,`grp`,`label`,`help_text`,`value_type`,`unit`,`min_value`,`max_value`,`enum_values`,`sort_order`) values ('ATTENDANCE_FROM_DCR','Attendance','Attendance from the DCR','A working day with no submitted DCR (and no leave) is absent and its pay is cut. Office staff are not checked','BOOL',NULL,NULL,NULL,NULL,60),('ESI_EMPLOYEE_RATE','ESI','ESI - employee share','Percent of gross','DECIMAL','%','0','100',NULL,32),('ESI_EMPLOYER_RATE','ESI','ESI - employer share','Percent of gross','DECIMAL','%','0','100',NULL,33),('ESI_WAGE_LIMIT','ESI','ESI wage limit','ESI applies while gross is at or below this (verify with a CA)','DECIMAL','Rs','0',NULL,NULL,30),('ESI_WAGE_LIMIT_DISABLED','ESI','ESI wage limit - person with disability','Higher limit for employees marked disabled','DECIMAL','Rs','0',NULL,NULL,31),('MAKER_CHECKER_ON','General','Maker-checker for payroll','The person who processes a run cannot approve it','BOOL',NULL,NULL,NULL,NULL,2),('MONEY_ROUNDING','General','Rounding of money amounts','How a fraction of a rupee is rounded','ENUM',NULL,NULL,NULL,'NEAREST,FLOOR,CEIL',1),('NOTICE_DAYS','Employee','Default notice period','Days, used when an employee has none of their own','INT','days','0','365',NULL,11),('PAYROLL_REQUIRES_DCR','Attendance','Salary needs at least one DCR in the month','No salary slip for an employee who submitted no DCR (leave, working, attendance ... any) in the month. Office staff are not checked','BOOL',NULL,NULL,NULL,NULL,61),('PF_ADMIN_RATE','PF','PF admin charge rate','Percent, employer cost','DECIMAL','%','0','100',NULL,25),('PF_EDLI_RATE','PF','EDLI rate','Percent, employer cost','DECIMAL','%','0','100',NULL,24),('PF_EMPLOYEE_RATE','PF','PF - employee share','Percent of PF wage','DECIMAL','%','0','100',NULL,21),('PF_EMPLOYER_EPF_RATE','PF','PF - employer EPF share','Percent of PF wage (EPF a/c 01)','DECIMAL','%','0','100',NULL,22),('PF_EMPLOYER_EPS_RATE','PF','PF - employer EPS share','Percent of PF wage (pension a/c 10)','DECIMAL','%','0','100',NULL,23),('PF_WAGE_CEILING','PF','PF wage ceiling','Monthly wage up to which PF is computed (verify with a CA)','DECIMAL','Rs','0',NULL,NULL,20),('PROBATION_MONTHS','Employee','Default probation period','Months, used when an employee has none of their own','INT','months','0','24',NULL,10),('PT_ANNUAL_CAP','PT','Professional tax - yearly cap','Most PT a person pays in a year','DECIMAL','Rs','0',NULL,NULL,40),('WAGE_RULE_MIN_PERCENT','Wages','Wage rule - minimum percent','Basic + DA must be at least this percent of total remuneration (verify with a CA)','DECIMAL','%','0','100',NULL,50),('WAGE_RULE_MODE','Wages','Wage rule - what to do on breach','OFF / WARN / BLOCK','ENUM',NULL,NULL,NULL,'OFF,WARN,BLOCK',51);

/*Table structure for table `hr_slip_config` */

DROP TABLE IF EXISTS `hr_slip_config`;

CREATE TABLE `hr_slip_config` (
  `company_id` int unsigned NOT NULL DEFAULT '1',
  `title` varchar(80) NOT NULL DEFAULT 'Salary Slip',
  `header_note` varchar(300) DEFAULT NULL,
  `footer_note` varchar(300) DEFAULT 'This is a computer generated payslip and does not need a signature.',
  `show_logo` tinyint(1) NOT NULL DEFAULT '1',
  `show_address` tinyint(1) NOT NULL DEFAULT '1',
  `show_employer_contrib` tinyint(1) NOT NULL DEFAULT '0',
  `show_bank` tinyint(1) NOT NULL DEFAULT '1',
  `show_statutory_ids` tinyint(1) NOT NULL DEFAULT '1',
  `show_attendance` tinyint(1) NOT NULL DEFAULT '1',
  `show_net_in_words` tinyint(1) NOT NULL DEFAULT '1',
  `show_ytd` tinyint(1) NOT NULL DEFAULT '0',
  `accent_color` varchar(9) NOT NULL DEFAULT '#d9441a',
  `signatory_label` varchar(60) DEFAULT NULL,
  `updated_by` varchar(40) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`company_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='what the salary slip shows and how it looks';

/*Data for the table `hr_slip_config` */

insert  into `hr_slip_config`(`company_id`,`title`,`header_note`,`footer_note`,`show_logo`,`show_address`,`show_employer_contrib`,`show_bank`,`show_statutory_ids`,`show_attendance`,`show_net_in_words`,`show_ytd`,`accent_color`,`signatory_label`,`updated_by`,`updated_at`) values (1,'Salary Slip',NULL,'This is a computer generated payslip and does not need a signature.',1,1,0,1,1,1,1,0,'#d9441a',NULL,'ACME001','2026-11-11 10:29:24');

/*Table structure for table `image_type_master` */

DROP TABLE IF EXISTS `image_type_master`;

CREATE TABLE `image_type_master` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `image_type_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `image_type_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `short_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `display_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_image_type_code` (`image_type_code`),
  UNIQUE KEY `uk_image_type_name` (`image_type_name`),
  KEY `idx_active` (`is_active`),
  KEY `idx_display_order` (`display_order`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `image_type_master` */

insert  into `image_type_master`(`id`,`image_type_code`,`image_type_name`,`short_name`,`description`,`display_order`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,'METER','Meter Reading','Meter Reading',NULL,1,1,'ACME001','2026-10-08 10:33:10','ACME001','2026-10-08 10:33:10');

/*Table structure for table `item_composition` */

DROP TABLE IF EXISTS `item_composition`;

CREATE TABLE `item_composition` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `item_id` bigint unsigned NOT NULL COMMENT '-> item_master.id',
  `molecule_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'typed by the user, e.g. Paracetamol',
  `molecule_key` varchar(150) COLLATE utf8mb4_unicode_ci GENERATED ALWAYS AS (lower(trim(`molecule_name`))) STORED,
  `strength` decimal(12,3) DEFAULT NULL COMMENT 'e.g. 500',
  `strength_unit` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'mg / mcg / g / ml / IU / % w/w',
  `per_qty` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'per tablet / per 5 ml',
  `sort_order` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_comp_item_molecule` (`item_id`,`molecule_key`),
  KEY `idx_comp_molecule` (`molecule_key`),
  CONSTRAINT `fk_comp_item` FOREIGN KEY (`item_id`) REFERENCES `item_master` (`id`) ON DELETE CASCADE,
  CONSTRAINT `chk_comp_strength` CHECK (((`strength` is null) or (`strength` > 0)))
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `item_composition` */

insert  into `item_composition`(`id`,`item_id`,`molecule_name`,`molecule_key`,`strength`,`strength_unit`,`per_qty`,`sort_order`) values (9,1,'Paracetamol','paracetamol','500.000','mg','1',1),(10,1,'Paracetamol2','paracetamol2','325.000','mg','1',2),(15,2,'Paracetamol','paracetamol','500.000','mg','1',1),(16,2,'Paracetamol2','paracetamol2','325.000','mg','1',2);

/*Table structure for table `item_master` */

DROP TABLE IF EXISTS `item_master`;

CREATE TABLE `item_master` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `item_code` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'business code, same in every state (old item_code)',
  `item_name` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `short_name` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `item_type_id` bigint unsigned NOT NULL COMMENT '-> item_type_master.id (Product / Sample / Gift / Input ...)',
  `division_id` bigint DEFAULT NULL COMMENT '-> division_master.oid',
  `brand_id` bigint unsigned DEFAULT NULL COMMENT '-> brand_master.id',
  `item_class` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'old item_class / class',
  `manufacturer` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'old Company_Name',
  `pack_size` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'e.g. 10x10',
  `sample_pack_size` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `uom` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'strip / bottle / tube ...',
  `hsn_code` varchar(8) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `gst_rate` decimal(5,2) DEFAULT NULL COMMENT 'e.g. 12.00',
  `composition_text` varchar(1000) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'auto-built from item_composition, for lists / search',
  `image_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'e.g. itemMaster/Dolo 650.jpg (user file name kept)',
  `image_type` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'MIME type as text',
  `image_size` bigint DEFAULT NULL,
  `image_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'original file name',
  `thumbnail_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'e.g. itemMaster/thumbnail/Dolo 650_thumb.jpg',
  `thumbnail_type` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `item_code_main` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'kept from 2012 table',
  `legacy_set_id` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'old set_id',
  `legacy_new_set_id` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'old new_set_id',
  `status` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `created_by` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `updated_by` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `version` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_item_code` (`item_code`),
  KEY `idx_item_name` (`item_name`),
  KEY `idx_item_type_status` (`item_type_id`,`status`),
  KEY `idx_item_division` (`division_id`),
  KEY `idx_item_brand` (`brand_id`),
  CONSTRAINT `fk_item_brand` FOREIGN KEY (`brand_id`) REFERENCES `brand_master` (`id`),
  CONSTRAINT `fk_item_division` FOREIGN KEY (`division_id`) REFERENCES `division_master` (`oid`),
  CONSTRAINT `fk_item_type` FOREIGN KEY (`item_type_id`) REFERENCES `item_type_master` (`id`),
  CONSTRAINT `chk_item_gst` CHECK (((`gst_rate` is null) or ((`gst_rate` >= 0) and (`gst_rate` <= 100)))),
  CONSTRAINT `chk_item_hsn` CHECK (((`hsn_code` is null) or regexp_like(`hsn_code`,_utf8mb3'^[0-9]{4,8}$')))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `item_master` */

insert  into `item_master`(`id`,`item_code`,`item_name`,`short_name`,`item_type_id`,`division_id`,`brand_id`,`item_class`,`manufacturer`,`pack_size`,`sample_pack_size`,`uom`,`hsn_code`,`gst_rate`,`composition_text`,`image_path`,`image_type`,`image_size`,`image_name`,`thumbnail_path`,`thumbnail_type`,`item_code_main`,`legacy_set_id`,`legacy_new_set_id`,`status`,`created_at`,`created_by`,`updated_at`,`updated_by`,`version`) values (1,'DOLO650','Dolo 650','Dolo 650',2,1,2,NULL,'Opt CRM','10x10','10x10','piece','30049','12.00','Paracetamol 500 mg + Paracetamol2 325 mg','itemMaster/Racon_logo-1-removebg-preview.png','image/png',73517,'Racon_logo-1-removebg-preview.png','itemMaster/thumbnail/Racon_logo-1-removebg-preview_thumb.png','image/png',NULL,NULL,NULL,1,'2026-10-17 07:20:13','ACME001','2026-10-17 10:48:35','ACME001',5),(2,'SP01','Dolo 650 (Sample)','Dolo 650',3,1,2,NULL,'Opt CRM','10x10',NULL,'piece','30049','12.00','Paracetamol 500 mg + Paracetamol2 325 mg',NULL,NULL,NULL,NULL,NULL,NULL,'DOLO650',NULL,NULL,1,'2026-10-17 11:37:04','ACME001','2026-10-17 11:37:04','ACME001',1);

/*Table structure for table `item_rate` */

DROP TABLE IF EXISTS `item_rate`;

CREATE TABLE `item_rate` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `item_id` bigint unsigned NOT NULL COMMENT '-> item_master.id',
  `state_id` bigint DEFAULT NULL COMMENT '-> state_master.oid (old state_main); NULL = all states',
  `state_key` bigint GENERATED ALWAYS AS (ifnull(`state_id`,0)) STORED COMMENT 'lets the unique key cover All India',
  `effective_from` date NOT NULL,
  `effective_to` date DEFAULT NULL COMMENT 'NULL = current rate',
  `pts` decimal(12,2) DEFAULT NULL COMMENT 'price to stockist',
  `ptr` decimal(12,2) DEFAULT NULL COMMENT 'price to retailer',
  `mrp` decimal(12,2) DEFAULT NULL,
  `purchase_rate` decimal(12,2) DEFAULT NULL,
  `sample_rate` decimal(12,2) DEFAULT NULL,
  `discount_pct` decimal(5,2) DEFAULT NULL,
  `tax_included` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'old include_sttx',
  `legacy_item_id` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'old item_newid (one product x state row)',
  `status` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `created_by` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `updated_by` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_rate_item_state_from` (`item_id`,`state_key`,`effective_from`),
  UNIQUE KEY `uk_rate_legacy` (`legacy_item_id`),
  KEY `idx_rate_lookup` (`item_id`,`state_key`,`effective_from`,`effective_to`),
  KEY `idx_rate_state` (`state_id`),
  CONSTRAINT `fk_rate_item` FOREIGN KEY (`item_id`) REFERENCES `item_master` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_rate_state` FOREIGN KEY (`state_id`) REFERENCES `state_master` (`oid`),
  CONSTRAINT `chk_rate_dates` CHECK (((`effective_to` is null) or (`effective_to` >= `effective_from`))),
  CONSTRAINT `chk_rate_discount` CHECK (((`discount_pct` is null) or ((`discount_pct` >= 0) and (`discount_pct` <= 100)))),
  CONSTRAINT `chk_rate_order` CHECK ((((`mrp` is null) or (`ptr` is null) or (`mrp` >= `ptr`)) and ((`ptr` is null) or (`pts` is null) or (`ptr` >= `pts`)))),
  CONSTRAINT `chk_rate_positive` CHECK (((coalesce(`pts`,0) >= 0) and (coalesce(`ptr`,0) >= 0) and (coalesce(`mrp`,0) >= 0) and (coalesce(`purchase_rate`,0) >= 0) and (coalesce(`sample_rate`,0) >= 0)))
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `item_rate` */

insert  into `item_rate`(`id`,`item_id`,`state_id`,`state_key`,`effective_from`,`effective_to`,`pts`,`ptr`,`mrp`,`purchase_rate`,`sample_rate`,`discount_pct`,`tax_included`,`legacy_item_id`,`status`,`created_at`,`created_by`,`updated_at`,`updated_by`) values (1,1,3,3,'2026-10-17','2026-10-17','100.00','155.00','255.00','90.00','0.00','10.00',0,NULL,1,'2026-10-17 07:22:12','ACME001','2026-10-17 10:48:35','ACME001'),(2,1,2,2,'2026-10-17','2026-10-31','120.00','150.00','300.00','100.00','0.00','15.00',0,NULL,1,'2026-10-17 10:48:35','ACME001','2026-10-17 10:48:35','ACME001'),(3,2,1,1,'2026-10-17',NULL,'100.00',NULL,NULL,NULL,'100.00',NULL,0,NULL,1,'2026-10-17 11:37:04','ACME001','2026-10-17 11:37:04','ACME001'),(4,2,3,3,'2026-10-17',NULL,'100.00',NULL,NULL,NULL,'100.00',NULL,0,NULL,1,'2026-10-17 11:37:04','ACME001','2026-10-17 11:37:04','ACME001'),(5,2,2,2,'2026-10-17',NULL,'100.00',NULL,NULL,NULL,'100.00',NULL,0,NULL,1,'2026-10-17 11:37:04','ACME001','2026-10-17 11:37:04','ACME001');

/*Table structure for table `item_type_master` */

DROP TABLE IF EXISTS `item_type_master`;

CREATE TABLE `item_type_master` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `item_type_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `item_type_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `short_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dcr_panel` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'DCR check-out panel that lists this item type: POB (detailed + POB qty) / SAMPLE / INPUT; NULL = not offered in the DCR',
  `display_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_item_type_code` (`item_type_code`),
  UNIQUE KEY `uk_item_type_name` (`item_type_name`),
  KEY `idx_active` (`is_active`),
  KEY `idx_display_order` (`display_order`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `item_type_master` */

insert  into `item_type_master`(`id`,`item_type_code`,`item_type_name`,`short_name`,`description`,`dcr_panel`,`display_order`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,'Tab','Tablet','Tab',NULL,NULL,1,0,'acme','2026-08-04 18:11:02','ACME001','2026-10-17 11:06:01'),(2,'PRODUCT','Product','PRD','Saleable product (PTS / PTR / MRP needed in rates)','POB',1,1,'seed','2026-10-17 12:43:01',NULL,'2026-11-09 16:22:21'),(3,'SAMPLE','Sample','SMP','Free sample','SAMPLE',2,1,'seed','2026-10-17 12:43:01',NULL,'2026-11-09 16:22:21'),(4,'GIFT','Gift','GFT','Gift item',NULL,3,1,'seed','2026-10-17 12:43:01',NULL,'2026-10-17 12:43:01'),(5,'INPUT','Input','INP','Promotional input','INPUT',4,1,'seed','2026-10-17 12:43:01',NULL,'2026-11-09 16:22:21');

/*Table structure for table `label_master` */

DROP TABLE IF EXISTS `label_master`;

CREATE TABLE `label_master` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `label_key` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `label_value` varchar(400) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `lang` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'en',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Y',
  `updated_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_label` (`label_key`,`lang`),
  KEY `ix_label_status` (`lang`,`status`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `label_master` */

insert  into `label_master`(`oid`,`label_key`,`label_value`,`lang`,`status`,`updated_on`) values (1,'topbar.searchMenu','MENU SEARCH','hi','Y','2026-08-01 22:22:07');

/*Table structure for table `marquee_message` */

DROP TABLE IF EXISTS `marquee_message`;

CREATE TABLE `marquee_message` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'row id',
  `message_html` text NOT NULL COMMENT 'the message, HTML allowed (b, i, u, a, span, br ...); placeholders {name} {empCode} {designation} {hq} {state} {manager} {date}',
  `speed` smallint unsigned NOT NULL DEFAULT '60' COMMENT 'scroll speed in pixels per second',
  `starts_at` datetime DEFAULT NULL COMMENT 'show from (empty = now)',
  `ends_at` datetime DEFAULT NULL COMMENT 'show until (empty = no end)',
  `sort_order` smallint NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(40) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_marquee_active` (`is_active`,`starts_at`,`ends_at`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='scrolling message in the page header; no row in marquee_target = shown to everyone';

/*Data for the table `marquee_message` */

insert  into `marquee_message`(`id`,`message_html`,`speed`,`starts_at`,`ends_at`,`sort_order`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,'Welcome <b>{name}</b> HQ {hq}<span style=\'color:#d9441a\'>Target this month: 50 calls</span> {manager}',30,'2026-11-10 13:09:00','2026-11-30 13:10:00',0,1,'ACME001','2026-11-10 13:10:11','ACME001','2026-11-10 13:54:35');

/*Table structure for table `marquee_target` */

DROP TABLE IF EXISTS `marquee_target`;

CREATE TABLE `marquee_target` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `marquee_id` int unsigned NOT NULL COMMENT '-> marquee_message.id',
  `target_type` varchar(12) NOT NULL COMMENT 'STATE / HQ / DESIGNATION / EMP',
  `target_value` varchar(40) NOT NULL COMMENT 'state oid / hq oid / designation id / emp_id',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_marquee_target` (`marquee_id`,`target_type`,`target_value`),
  KEY `ix_marquee_target` (`target_type`,`target_value`),
  CONSTRAINT `fk_mt_marquee` FOREIGN KEY (`marquee_id`) REFERENCES `marquee_message` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='who a marquee message is for';

/*Data for the table `marquee_target` */

/*Table structure for table `meeting_type_master` */

DROP TABLE IF EXISTS `meeting_type_master`;

CREATE TABLE `meeting_type_master` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `meeting_type_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `meeting_type_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `short_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `display_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_meeting_type_code` (`meeting_type_code`),
  UNIQUE KEY `uk_meeting_type_name` (`meeting_type_name`),
  KEY `idx_active` (`is_active`),
  KEY `idx_display_order` (`display_order`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `meeting_type_master` */

insert  into `meeting_type_master`(`id`,`meeting_type_code`,`meeting_type_name`,`short_name`,`description`,`display_order`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (2,'GM','General Meeting','G Meeting','General Meeting',1,1,'acme','2026-08-04 15:47:30','acme','2026-08-04 15:47:30');

/*Table structure for table `menu_audit_log` */

DROP TABLE IF EXISTS `menu_audit_log`;

CREATE TABLE `menu_audit_log` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `menu_item_id` bigint DEFAULT NULL,
  `label` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `menu_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `action` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `changed_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `changed_at` datetime NOT NULL,
  `details` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id`),
  KEY `idx_menu_audit_item` (`menu_item_id`),
  KEY `idx_menu_audit_changed_at` (`changed_at`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `menu_audit_log` */

insert  into `menu_audit_log`(`id`,`menu_item_id`,`label`,`menu_type`,`action`,`changed_by`,`changed_at`,`details`) values (1,704,'ZZ Test Menu','WEB','CREATE','ACME-ADMIN','2026-08-05 08:50:26',NULL),(2,704,'ZZ Test Menu Renamed','APP','UPDATE','ACME-ADMIN','2026-08-05 08:50:27','menuType: \'WEB\' -> \'APP\'; label: \'ZZ Test Menu\' -> \'ZZ Test Menu Renamed\'; target: \'_SELF\' -> \'null\'; sortOrder: \'0\' -> \'99\''),(3,704,'ZZ Test Menu Renamed','APP','DEACTIVATE','ACME-ADMIN','2026-08-05 08:50:27',NULL),(4,704,'ZZ Test Menu Renamed','APP','ACTIVATE','ACME-ADMIN','2026-08-05 08:50:27',NULL),(5,704,'ZZ Test Menu Renamed','APP','DELETE','ACME-ADMIN','2026-08-05 08:50:27',NULL),(6,705,'ZZ Web Leaf','WEB','CREATE','ACME-ADMIN','2026-08-05 08:51:06',NULL),(7,705,'ZZ Web Leaf','WEB','DELETE','ACME-ADMIN','2026-08-05 08:51:06',NULL),(8,2,'Master','WEB','UPDATE','ACME','2026-08-05 08:59:11','label: \'Masters\' -> \'Master\'');

/*Table structure for table `menu_visibility` */

DROP TABLE IF EXISTS `menu_visibility`;

CREATE TABLE `menu_visibility` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `menu_item_id` bigint NOT NULL,
  `parent_id` bigint DEFAULT NULL,
  `sort_order` int DEFAULT NULL,
  `is_visible` tinyint(1) NOT NULL DEFAULT '1',
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_menu_visibility` (`emp_id`,`menu_item_id`),
  KEY `ix_menu_visibility_emp` (`emp_id`)
) ENGINE=InnoDB AUTO_INCREMENT=201 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `menu_visibility` */

insert  into `menu_visibility`(`id`,`emp_id`,`menu_item_id`,`parent_id`,`sort_order`,`is_visible`,`updated_at`) values (180,'ACME',106,NULL,0,1,'2026-08-03 12:14:45'),(181,'ACME',104,NULL,1,1,'2026-08-03 12:14:45'),(182,'ACME',105,NULL,2,1,'2026-08-03 12:14:45'),(183,'ACME',102,502,0,1,'2026-08-03 12:14:45'),(184,'ACME',530,NULL,1,1,'2026-08-03 12:14:45'),(185,'ACME',531,NULL,2,1,'2026-08-03 12:14:45'),(186,'ACME',532,NULL,3,1,'2026-08-03 12:14:45'),(187,'ACME',533,NULL,4,1,'2026-08-03 12:14:45'),(188,'ACME',534,NULL,5,1,'2026-08-03 12:14:45'),(189,'ACME',535,NULL,6,1,'2026-08-03 12:14:45'),(190,'ACME',536,NULL,7,1,'2026-08-03 12:14:45'),(191,'ACME',537,NULL,8,1,'2026-08-03 12:14:45'),(192,'ACME',538,NULL,9,1,'2026-08-03 12:14:45'),(193,'ACME',539,NULL,10,1,'2026-08-03 12:14:45'),(194,'ACME',540,NULL,11,1,'2026-08-03 12:14:45'),(195,'ACME',541,NULL,12,1,'2026-08-03 12:14:45'),(196,'ACME',542,NULL,13,1,'2026-08-03 12:14:45'),(197,'ACME',543,NULL,14,1,'2026-08-03 12:14:45'),(198,'ACME',544,NULL,15,1,'2026-08-03 12:14:45'),(199,'ACME',702,NULL,0,1,'2026-08-03 12:14:45'),(200,'ACME',703,NULL,2,1,'2026-08-03 12:14:45');

/*Table structure for table `permission_assignment` */

DROP TABLE IF EXISTS `permission_assignment`;

CREATE TABLE `permission_assignment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `target_type` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `target_value` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `permission_code` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `allowed` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime DEFAULT NULL,
  `created_by` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `updated_by` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_permission_assignment_target` (`target_type`,`target_value`,`permission_code`)
) ENGINE=InnoDB AUTO_INCREMENT=565 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `permission_assignment` */

insert  into `permission_assignment`(`id`,`target_type`,`target_value`,`permission_code`,`allowed`,`created_at`,`created_by`,`updated_at`,`updated_by`) values (1,'EMP_ID','ACM205','COLUMN_SETTINGS',1,'2026-10-08 10:05:04','ACME001','2026-10-08 10:05:04','ACME001'),(2,'EMP_ID','ACM205','BRAND_SAVE',0,'2026-10-17 07:06:17','ACME001','2026-10-17 07:06:17','ACME001'),(3,'EMP_ID','ACME001','COLUMN_SETTINGS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(4,'EMP_ID','ACM217','COLUMN_SETTINGS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(5,'EMP_ID','ACM216','COLUMN_SETTINGS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(6,'EMP_ID','ACM215','COLUMN_SETTINGS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(7,'EMP_ID','ACM214','COLUMN_SETTINGS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(8,'EMP_ID','ACM213','COLUMN_SETTINGS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(9,'EMP_ID','ACM212','COLUMN_SETTINGS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(10,'EMP_ID','ACM211','COLUMN_SETTINGS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(11,'EMP_ID','ACM210','COLUMN_SETTINGS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(12,'EMP_ID','ACM209','COLUMN_SETTINGS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(13,'EMP_ID','ACM218','COLUMN_SETTINGS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(14,'EMP_ID','ACM208','COLUMN_SETTINGS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(15,'EMP_ID','ACM207','COLUMN_SETTINGS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(16,'EMP_ID','ACM220','COLUMN_SETTINGS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(17,'EMP_ID','ACM219','COLUMN_SETTINGS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(18,'EMP_ID','ACM206','COLUMN_SETTINGS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(19,'EMP_ID','ACME001','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(20,'EMP_ID','ACM217','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(21,'EMP_ID','ACM216','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(22,'EMP_ID','ACM215','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(23,'EMP_ID','ACM214','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(24,'EMP_ID','ACM213','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(25,'EMP_ID','ACM212','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(26,'EMP_ID','ACM211','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(27,'EMP_ID','ACM210','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(28,'EMP_ID','ACM209','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(29,'EMP_ID','ACM218','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(30,'EMP_ID','ACM208','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(31,'EMP_ID','ACM207','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(32,'EMP_ID','ACM220','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(33,'EMP_ID','ACM219','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(34,'EMP_ID','ACM206','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(35,'EMP_ID','ACM205','DESIGNATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(36,'EMP_ID','ACME001','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(37,'EMP_ID','ACM217','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(38,'EMP_ID','ACM216','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(39,'EMP_ID','ACM215','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(40,'EMP_ID','ACM214','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(41,'EMP_ID','ACM213','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(42,'EMP_ID','ACM212','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(43,'EMP_ID','ACM211','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(44,'EMP_ID','ACM210','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(45,'EMP_ID','ACM209','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(46,'EMP_ID','ACM218','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(47,'EMP_ID','ACM208','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(48,'EMP_ID','ACM207','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(49,'EMP_ID','ACM220','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(50,'EMP_ID','ACM219','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(51,'EMP_ID','ACM206','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(52,'EMP_ID','ACM205','DESIGNATION_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(53,'EMP_ID','ACME001','BRAND_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(54,'EMP_ID','ACM217','BRAND_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(55,'EMP_ID','ACM216','BRAND_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(56,'EMP_ID','ACM215','BRAND_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(57,'EMP_ID','ACM214','BRAND_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(58,'EMP_ID','ACM213','BRAND_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(59,'EMP_ID','ACM212','BRAND_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(60,'EMP_ID','ACM211','BRAND_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(61,'EMP_ID','ACM210','BRAND_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(62,'EMP_ID','ACM209','BRAND_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(63,'EMP_ID','ACM218','BRAND_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(64,'EMP_ID','ACM208','BRAND_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(65,'EMP_ID','ACM207','BRAND_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(66,'EMP_ID','ACM220','BRAND_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(67,'EMP_ID','ACM219','BRAND_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(68,'EMP_ID','ACM206','BRAND_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(69,'EMP_ID','ACME001','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(70,'EMP_ID','ACM217','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(71,'EMP_ID','ACM216','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(72,'EMP_ID','ACM215','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(73,'EMP_ID','ACM214','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(74,'EMP_ID','ACM213','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(75,'EMP_ID','ACM212','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(76,'EMP_ID','ACM211','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(77,'EMP_ID','ACM210','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(78,'EMP_ID','ACM209','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(79,'EMP_ID','ACM218','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(80,'EMP_ID','ACM208','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(81,'EMP_ID','ACM207','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(82,'EMP_ID','ACM220','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(83,'EMP_ID','ACM219','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(84,'EMP_ID','ACM206','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(85,'EMP_ID','ACM205','BRAND_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(86,'EMP_ID','ACME001','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(87,'EMP_ID','ACM217','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(88,'EMP_ID','ACM216','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(89,'EMP_ID','ACM215','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(90,'EMP_ID','ACM214','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(91,'EMP_ID','ACM213','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(92,'EMP_ID','ACM212','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(93,'EMP_ID','ACM211','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(94,'EMP_ID','ACM210','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(95,'EMP_ID','ACM209','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(96,'EMP_ID','ACM218','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(97,'EMP_ID','ACM208','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(98,'EMP_ID','ACM207','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(99,'EMP_ID','ACM220','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(100,'EMP_ID','ACM219','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(101,'EMP_ID','ACM206','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(102,'EMP_ID','ACM205','ITEM_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(103,'EMP_ID','ACME001','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(104,'EMP_ID','ACM217','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(105,'EMP_ID','ACM216','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(106,'EMP_ID','ACM215','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(107,'EMP_ID','ACM214','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(108,'EMP_ID','ACM213','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(109,'EMP_ID','ACM212','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(110,'EMP_ID','ACM211','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(111,'EMP_ID','ACM210','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(112,'EMP_ID','ACM209','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(113,'EMP_ID','ACM218','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(114,'EMP_ID','ACM208','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(115,'EMP_ID','ACM207','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(116,'EMP_ID','ACM220','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(117,'EMP_ID','ACM219','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(118,'EMP_ID','ACM206','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(119,'EMP_ID','ACM205','ITEM_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(120,'EMP_ID','ACME001','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(121,'EMP_ID','ACM217','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(122,'EMP_ID','ACM216','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(123,'EMP_ID','ACM215','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(124,'EMP_ID','ACM214','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(125,'EMP_ID','ACM213','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(126,'EMP_ID','ACM212','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(127,'EMP_ID','ACM211','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(128,'EMP_ID','ACM210','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(129,'EMP_ID','ACM209','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(130,'EMP_ID','ACM218','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(131,'EMP_ID','ACM208','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(132,'EMP_ID','ACM207','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(133,'EMP_ID','ACM220','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(134,'EMP_ID','ACM219','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(135,'EMP_ID','ACM206','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(136,'EMP_ID','ACM205','ITEM_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(137,'EMP_ID','ACME001','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(138,'EMP_ID','ACM217','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(139,'EMP_ID','ACM216','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(140,'EMP_ID','ACM215','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(141,'EMP_ID','ACM214','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(142,'EMP_ID','ACM213','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(143,'EMP_ID','ACM212','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(144,'EMP_ID','ACM211','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(145,'EMP_ID','ACM210','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(146,'EMP_ID','ACM209','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(147,'EMP_ID','ACM218','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(148,'EMP_ID','ACM208','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(149,'EMP_ID','ACM207','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(150,'EMP_ID','ACM220','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(151,'EMP_ID','ACM219','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(152,'EMP_ID','ACM206','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(153,'EMP_ID','ACM205','USER_PASSWORD_RESET',0,'2026-11-09 15:31:03','migration-92',NULL,NULL),(154,'EMP_ID','ACME001','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(155,'EMP_ID','ACM217','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(156,'EMP_ID','ACM216','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(157,'EMP_ID','ACM215','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(158,'EMP_ID','ACM214','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(159,'EMP_ID','ACM213','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(160,'EMP_ID','ACM212','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(161,'EMP_ID','ACM211','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(162,'EMP_ID','ACM210','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(163,'EMP_ID','ACM209','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(164,'EMP_ID','ACM218','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(165,'EMP_ID','ACM208','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(166,'EMP_ID','ACM207','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(167,'EMP_ID','ACM220','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(168,'EMP_ID','ACM219','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(169,'EMP_ID','ACM206','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(170,'EMP_ID','ACM205','CLIENT_MASTER_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(171,'EMP_ID','ACME001','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(172,'EMP_ID','ACM217','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(173,'EMP_ID','ACM216','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(174,'EMP_ID','ACM215','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(175,'EMP_ID','ACM214','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(176,'EMP_ID','ACM213','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(177,'EMP_ID','ACM212','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(178,'EMP_ID','ACM211','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(179,'EMP_ID','ACM210','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(180,'EMP_ID','ACM209','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(181,'EMP_ID','ACM218','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(182,'EMP_ID','ACM208','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(183,'EMP_ID','ACM207','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(184,'EMP_ID','ACM220','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(185,'EMP_ID','ACM219','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(186,'EMP_ID','ACM206','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(187,'EMP_ID','ACM205','CLIENT_MASTER_STATUS',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(188,'EMP_ID','ACME001','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(189,'EMP_ID','ACM217','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(190,'EMP_ID','ACM216','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(191,'EMP_ID','ACM215','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(192,'EMP_ID','ACM214','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(193,'EMP_ID','ACM213','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(194,'EMP_ID','ACM212','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(195,'EMP_ID','ACM211','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(196,'EMP_ID','ACM210','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(197,'EMP_ID','ACM209','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(198,'EMP_ID','ACM218','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(199,'EMP_ID','ACM208','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(200,'EMP_ID','ACM207','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(201,'EMP_ID','ACM220','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(202,'EMP_ID','ACM219','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(203,'EMP_ID','ACM206','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(204,'EMP_ID','ACM205','CLIENT_MASTER_UPLOAD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(205,'EMP_ID','ACME001','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(206,'EMP_ID','ACM217','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(207,'EMP_ID','ACM216','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(208,'EMP_ID','ACM215','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(209,'EMP_ID','ACM214','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(210,'EMP_ID','ACM213','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(211,'EMP_ID','ACM212','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(212,'EMP_ID','ACM211','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(213,'EMP_ID','ACM210','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(214,'EMP_ID','ACM209','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(215,'EMP_ID','ACM218','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(216,'EMP_ID','ACM208','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(217,'EMP_ID','ACM207','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(218,'EMP_ID','ACM220','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(219,'EMP_ID','ACM219','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(220,'EMP_ID','ACM206','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(221,'EMP_ID','ACM205','CLIENT_MASTER_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(222,'EMP_ID','ACME001','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(223,'EMP_ID','ACM217','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(224,'EMP_ID','ACM216','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(225,'EMP_ID','ACM215','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(226,'EMP_ID','ACM214','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(227,'EMP_ID','ACM213','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(228,'EMP_ID','ACM212','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(229,'EMP_ID','ACM211','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(230,'EMP_ID','ACM210','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(231,'EMP_ID','ACM209','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(232,'EMP_ID','ACM218','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(233,'EMP_ID','ACM208','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(234,'EMP_ID','ACM207','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(235,'EMP_ID','ACM220','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(236,'EMP_ID','ACM219','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(237,'EMP_ID','ACM206','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(238,'EMP_ID','ACM205','SALUTATION_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(239,'EMP_ID','ACME001','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(240,'EMP_ID','ACM217','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(241,'EMP_ID','ACM216','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(242,'EMP_ID','ACM215','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(243,'EMP_ID','ACM214','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(244,'EMP_ID','ACM213','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(245,'EMP_ID','ACM212','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(246,'EMP_ID','ACM211','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(247,'EMP_ID','ACM210','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(248,'EMP_ID','ACM209','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(249,'EMP_ID','ACM218','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(250,'EMP_ID','ACM208','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(251,'EMP_ID','ACM207','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(252,'EMP_ID','ACM220','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(253,'EMP_ID','ACM219','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(254,'EMP_ID','ACM206','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(255,'EMP_ID','ACM205','CLIENT_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(256,'EMP_ID','ACME001','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(257,'EMP_ID','ACM217','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(258,'EMP_ID','ACM216','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(259,'EMP_ID','ACM215','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(260,'EMP_ID','ACM214','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(261,'EMP_ID','ACM213','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(262,'EMP_ID','ACM212','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(263,'EMP_ID','ACM211','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(264,'EMP_ID','ACM210','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(265,'EMP_ID','ACM209','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(266,'EMP_ID','ACM218','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(267,'EMP_ID','ACM208','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(268,'EMP_ID','ACM207','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(269,'EMP_ID','ACM220','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(270,'EMP_ID','ACM219','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(271,'EMP_ID','ACM206','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(272,'EMP_ID','ACM205','CLIENT_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(273,'EMP_ID','ACME001','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(274,'EMP_ID','ACM217','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(275,'EMP_ID','ACM216','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(276,'EMP_ID','ACM215','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(277,'EMP_ID','ACM214','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(278,'EMP_ID','ACM213','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(279,'EMP_ID','ACM212','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(280,'EMP_ID','ACM211','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(281,'EMP_ID','ACM210','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(282,'EMP_ID','ACM209','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(283,'EMP_ID','ACM218','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(284,'EMP_ID','ACM208','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(285,'EMP_ID','ACM207','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(286,'EMP_ID','ACM220','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(287,'EMP_ID','ACM219','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(288,'EMP_ID','ACM206','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(289,'EMP_ID','ACM205','TEAM_HIERARCHY_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(290,'EMP_ID','ACME001','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(291,'EMP_ID','ACM217','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(292,'EMP_ID','ACM216','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(293,'EMP_ID','ACM215','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(294,'EMP_ID','ACM214','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(295,'EMP_ID','ACM213','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(296,'EMP_ID','ACM212','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(297,'EMP_ID','ACM211','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(298,'EMP_ID','ACM210','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(299,'EMP_ID','ACM209','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(300,'EMP_ID','ACM218','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(301,'EMP_ID','ACM208','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(302,'EMP_ID','ACM207','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(303,'EMP_ID','ACM220','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(304,'EMP_ID','ACM219','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(305,'EMP_ID','ACM206','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(306,'EMP_ID','ACM205','EMP_DETAIL_ADD',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(307,'EMP_ID','ACME001','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(308,'EMP_ID','ACM217','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(309,'EMP_ID','ACM216','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(310,'EMP_ID','ACM215','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(311,'EMP_ID','ACM214','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(312,'EMP_ID','ACM213','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(313,'EMP_ID','ACM212','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(314,'EMP_ID','ACM211','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(315,'EMP_ID','ACM210','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(316,'EMP_ID','ACM209','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(317,'EMP_ID','ACM218','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(318,'EMP_ID','ACM208','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(319,'EMP_ID','ACM207','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(320,'EMP_ID','ACM220','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(321,'EMP_ID','ACM219','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(322,'EMP_ID','ACM206','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(323,'EMP_ID','ACM205','AREA_DELETE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(324,'EMP_ID','ACME001','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(325,'EMP_ID','ACM217','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(326,'EMP_ID','ACM216','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(327,'EMP_ID','ACM215','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(328,'EMP_ID','ACM214','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(329,'EMP_ID','ACM213','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(330,'EMP_ID','ACM212','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(331,'EMP_ID','ACM211','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(332,'EMP_ID','ACM210','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(333,'EMP_ID','ACM209','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(334,'EMP_ID','ACM218','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(335,'EMP_ID','ACM208','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(336,'EMP_ID','ACM207','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(337,'EMP_ID','ACM220','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(338,'EMP_ID','ACM219','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(339,'EMP_ID','ACM206','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(340,'EMP_ID','ACM205','AREA_ADD_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(341,'EMP_ID','ACME001','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(342,'EMP_ID','ACM217','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(343,'EMP_ID','ACM216','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(344,'EMP_ID','ACM215','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(345,'EMP_ID','ACM214','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(346,'EMP_ID','ACM213','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(347,'EMP_ID','ACM212','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(348,'EMP_ID','ACM211','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(349,'EMP_ID','ACM210','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(350,'EMP_ID','ACM209','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(351,'EMP_ID','ACM218','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(352,'EMP_ID','ACM208','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(353,'EMP_ID','ACM207','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(354,'EMP_ID','ACM220','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(355,'EMP_ID','ACM219','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(356,'EMP_ID','ACM206','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(357,'EMP_ID','ACM205','AREA_DELETE_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(358,'EMP_ID','ACME001','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(359,'EMP_ID','ACM217','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(360,'EMP_ID','ACM216','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(361,'EMP_ID','ACM215','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(362,'EMP_ID','ACM214','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(363,'EMP_ID','ACM213','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(364,'EMP_ID','ACM212','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(365,'EMP_ID','ACM211','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(366,'EMP_ID','ACM210','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(367,'EMP_ID','ACM209','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(368,'EMP_ID','ACM218','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(369,'EMP_ID','ACM208','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(370,'EMP_ID','ACM207','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(371,'EMP_ID','ACM220','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(372,'EMP_ID','ACM219','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(373,'EMP_ID','ACM206','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(374,'EMP_ID','ACM205','DCR_SAVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(375,'EMP_ID','ACME001','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(376,'EMP_ID','ACM217','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(377,'EMP_ID','ACM216','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(378,'EMP_ID','ACM215','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(379,'EMP_ID','ACM214','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(380,'EMP_ID','ACM213','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(381,'EMP_ID','ACM212','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(382,'EMP_ID','ACM211','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(383,'EMP_ID','ACM210','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(384,'EMP_ID','ACM209','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(385,'EMP_ID','ACM218','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(386,'EMP_ID','ACM208','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(387,'EMP_ID','ACM207','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(388,'EMP_ID','ACM220','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(389,'EMP_ID','ACM219','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(390,'EMP_ID','ACM206','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(391,'EMP_ID','ACM205','DCR_APPROVE',1,'2026-11-09 15:31:03','migration-92',NULL,NULL),(514,'EMP_ID','ACM205','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(515,'EMP_ID','ACM205','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(516,'EMP_ID','ACM205','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(517,'EMP_ID','ACM206','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(518,'EMP_ID','ACM206','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(519,'EMP_ID','ACM206','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(520,'EMP_ID','ACM219','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(521,'EMP_ID','ACM219','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(522,'EMP_ID','ACM219','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(523,'EMP_ID','ACM220','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(524,'EMP_ID','ACM220','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(525,'EMP_ID','ACM220','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(526,'EMP_ID','ACM207','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(527,'EMP_ID','ACM207','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(528,'EMP_ID','ACM207','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(529,'EMP_ID','ACM208','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(530,'EMP_ID','ACM208','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(531,'EMP_ID','ACM208','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(532,'EMP_ID','ACM218','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(533,'EMP_ID','ACM218','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(534,'EMP_ID','ACM218','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(535,'EMP_ID','ACM209','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(536,'EMP_ID','ACM209','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(537,'EMP_ID','ACM209','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(538,'EMP_ID','ACM210','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(539,'EMP_ID','ACM210','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(540,'EMP_ID','ACM210','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(541,'EMP_ID','ACM211','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(542,'EMP_ID','ACM211','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(543,'EMP_ID','ACM211','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(544,'EMP_ID','ACM212','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(545,'EMP_ID','ACM212','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(546,'EMP_ID','ACM212','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(547,'EMP_ID','ACM213','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(548,'EMP_ID','ACM213','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(549,'EMP_ID','ACM213','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(550,'EMP_ID','ACM214','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(551,'EMP_ID','ACM214','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(552,'EMP_ID','ACM214','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(553,'EMP_ID','ACM215','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(554,'EMP_ID','ACM215','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(555,'EMP_ID','ACM215','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(556,'EMP_ID','ACM216','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(557,'EMP_ID','ACM216','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(558,'EMP_ID','ACM216','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(559,'EMP_ID','ACM217','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(560,'EMP_ID','ACM217','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(561,'EMP_ID','ACM217','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(562,'EMP_ID','ACME001','TP_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(563,'EMP_ID','ACME001','TP_APPROVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL),(564,'EMP_ID','ACME001','HOLIDAY_SAVE',1,'2026-11-09 20:16:16','migration-95',NULL,NULL);

/*Table structure for table `permission_master` */

DROP TABLE IF EXISTS `permission_master`;

CREATE TABLE `permission_master` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `permission_code` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `module` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` tinyint(1) NOT NULL DEFAULT '1',
  `default_allowed` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime DEFAULT NULL,
  `created_by` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `updated_by` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_permission_master_code` (`permission_code`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `permission_master` */

insert  into `permission_master`(`id`,`permission_code`,`module`,`description`,`status`,`default_allowed`,`created_at`,`created_by`,`updated_at`,`updated_by`) values (1,'COLUMN_SETTINGS','Reports','Change / reset the column layout of reports and grids (whole company)',1,1,'2026-10-08 15:34:12','seed','2026-10-08 10:04:48','ACME001'),(2,'DESIGNATION_SAVE','Designation','Add / edit Designation',1,1,'2026-10-08 16:11:28','seed',NULL,NULL),(3,'DESIGNATION_STATUS','Designation','Activate / deactivate Designation',1,1,'2026-10-08 16:11:28','seed',NULL,NULL),(4,'BRAND_SAVE','Brand','Add / edit Brand',1,1,'2026-10-17 11:31:56','seed',NULL,NULL),(5,'BRAND_STATUS','Brand','Activate / deactivate Brand',1,1,'2026-10-17 11:31:56','seed',NULL,NULL),(6,'ITEM_SAVE','Item','Add / edit Item (with rates and composition)',1,1,'2026-10-17 12:43:02','seed',NULL,NULL),(7,'ITEM_STATUS','Item','Activate / deactivate Item',1,1,'2026-10-17 12:43:02','seed',NULL,NULL),(8,'ITEM_UPLOAD','Item','Bulk upload Items / Rates / Composition',1,1,'2026-10-17 12:43:02','seed',NULL,NULL),(9,'USER_PASSWORD_RESET','Password Reset','Reset the login password of other users',1,0,'2026-10-17 16:54:57','seed',NULL,NULL),(10,'CLIENT_MASTER_SAVE','Client Master','Add / edit Client Master',1,1,'2026-10-19 13:29:54','seed',NULL,NULL),(11,'CLIENT_MASTER_STATUS','Client Master','Activate / deactivate Client Master',1,1,'2026-10-19 13:29:54','seed',NULL,NULL),(12,'CLIENT_MASTER_UPLOAD','Client Master','Bulk Excel upload of Client Master',1,1,'2026-10-19 13:29:54','seed',NULL,NULL),(13,'CLIENT_MASTER_APPROVE','Client Master','Old code, replaced by CLIENT_ADD_APPROVE / CLIENT_DELETE_APPROVE',1,1,'2026-10-19 13:29:54','seed',NULL,NULL),(14,'SALUTATION_SAVE','Salutation','Add / edit / activate Salutation (Dr., Mr. ...)',1,1,'2026-10-19 14:02:11','seed',NULL,NULL),(15,'CLIENT_ADD_APPROVE','Client Master','Approve / reject NEW clients (step by role and team)',1,1,'2026-10-19 14:39:13','seed',NULL,NULL),(16,'CLIENT_DELETE_APPROVE','Client Master','Approve / reject client DELETE requests (step by role and team)',1,1,'2026-10-19 14:39:13','seed',NULL,NULL),(17,'TEAM_HIERARCHY_SAVE','Team Hierarchy','Add / move / remove team members (manager changes)',1,1,'2026-10-26 12:37:45','seed',NULL,NULL),(18,'EMP_DETAIL_ADD','Create Employee','Create a NEW employee (admin level by default; edit = EMP_DETAIL_SAVE)',1,1,'2026-11-04 13:21:44','seed',NULL,NULL),(20,'AREA_DELETE','Area','Ask for an Area to be deleted (own / team / all by role)',1,1,'2026-11-04 13:24:51','seed',NULL,NULL),(21,'AREA_ADD_APPROVE','Area','Approve / reject NEW areas (step by role and team)',1,1,'2026-11-04 13:24:51','seed',NULL,NULL),(22,'AREA_DELETE_APPROVE','Area','Approve / reject area DELETE requests (step by role and team)',1,1,'2026-11-04 13:24:51','seed',NULL,NULL),(23,'DCR_SAVE','DCR','Fill / submit my own DCR',1,1,'2026-11-09 13:14:00','seed',NULL,NULL),(24,'DCR_APPROVE','DCR','Approve / reject the DCR of my team (immediate manager, or admin)',1,1,'2026-11-09 13:14:00','seed',NULL,NULL),(27,'TP_SAVE','Tour Plan','Plan / submit my own tour plan',1,1,'2026-11-09 20:16:16','seed',NULL,NULL),(28,'TP_APPROVE','Tour Plan','Approve / reject tour plans (manager step / admin final)',1,1,'2026-11-09 20:16:16','seed',NULL,NULL),(29,'HOLIDAY_SAVE','Holiday','Add / edit holidays and weekly off days',1,1,'2026-11-09 20:16:16','seed',NULL,NULL);

/*Table structure for table `pin_master` */

DROP TABLE IF EXISTS `pin_master`;

CREATE TABLE `pin_master` (
  `id` int NOT NULL AUTO_INCREMENT,
  `emp_id` varchar(50) NOT NULL,
  `pin` varchar(20) NOT NULL,
  `app_version` varchar(200) DEFAULT NULL,
  `app_version_code` varchar(200) DEFAULT NULL,
  `android_version` varchar(200) DEFAULT NULL,
  `imei` varchar(200) DEFAULT NULL,
  `device_name` varchar(200) DEFAULT NULL,
  `model_no` varchar(200) DEFAULT NULL,
  `width` varchar(50) DEFAULT NULL,
  `height` varchar(50) DEFAULT NULL,
  `battery` varchar(10) DEFAULT NULL,
  `lat` varchar(50) DEFAULT NULL,
  `lon` varchar(50) DEFAULT NULL,
  `device_os` varchar(50) DEFAULT NULL,
  `creation_date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `last_modified_date_time` timestamp NULL DEFAULT NULL,
  `fcm_token` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `create_Date` datetime DEFAULT NULL,
  `is_valid` bit(1) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `pin_master` */

insert  into `pin_master`(`id`,`emp_id`,`pin`,`app_version`,`app_version_code`,`android_version`,`imei`,`device_name`,`model_no`,`width`,`height`,`battery`,`lat`,`lon`,`device_os`,`creation_date`,`last_modified_date_time`,`fcm_token`,`create_Date`,`is_valid`) values (1,'ACME','string','string',NULL,'string','string','string','string','string','string','string','string','string','string','2026-09-18 18:19:32',NULL,'string','2026-09-18 12:49:33',''),(2,'ACME','string','string',NULL,'string','string','string','string','string','string','string','string','string','string','2026-09-18 18:42:54',NULL,'string','2026-09-18 13:12:55',''),(3,'ACME001','string','string',NULL,'string','string','string','string','string','string','string','string','string','string','2026-09-18 18:44:00',NULL,'string','2026-09-18 13:14:01',''),(4,'ACME001','string','string',NULL,'string','string','string','string','string','string','string','string','string','string','2026-09-18 18:44:41',NULL,'string','2026-09-18 13:14:41',''),(5,'ACME001','string','string',NULL,'string','string','string','string','string','string','string','string','string','string','2026-09-18 18:48:34',NULL,'string','2026-09-18 13:18:34',''),(6,'ACME001','string','string',NULL,'string','string','string','string','string','string','string','string','string','string','2026-09-19 11:00:03',NULL,'string','2026-09-19 05:30:03',''),(7,'ACME001','string','string',NULL,'string','string','string','string','string','string','string','string','string','string','2026-09-19 11:00:12',NULL,'string','2026-09-19 05:30:12',''),(8,'ACME001','string','string',NULL,'string','string','string','string','string','string','string','string','string','string','2026-09-19 11:00:16',NULL,'string','2026-09-19 05:30:16','');

/*Table structure for table `product` */

DROP TABLE IF EXISTS `product`;

CREATE TABLE `product` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `price` decimal(12,2) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `product` */

insert  into `product`(`id`,`name`,`price`) values (1,'ACME Anvil','1200.00'),(2,'ACME Rocket','9500.00'),(3,'ACME Dynamite','300.00'),(4,'ACME Jetpack','15000.00');

/*Table structure for table `report_activity` */

DROP TABLE IF EXISTS `report_activity`;

CREATE TABLE `report_activity` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `report_key` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `report_label` varchar(160) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `filters_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `summary` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`oid`),
  KEY `idx_report_activity_user_report` (`username`,`report_key`,`created_at`)
) ENGINE=InnoDB AUTO_INCREMENT=48 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `report_activity` */

insert  into `report_activity`(`oid`,`username`,`report_key`,`report_label`,`filters_json`,`summary`,`created_at`) values (23,'acme','dcrreport','DCR Report','{\"divisionOid\":\"\",\"routeOid\":\"\",\"areaOid\":\"\",\"employeeOid\":\"\",\"workType\":\"\",\"quickRange\":\"\",\"fromDate\":\"\",\"toDate\":\"\"}','All records','2026-09-07 13:27:06'),(24,'acme','dcrreport','DCR Report','{\"divisionOid\":\"\",\"routeOid\":\"\",\"areaOid\":\"\",\"employeeOid\":\"\",\"workType\":\"\",\"quickRange\":\"LAST_7_DAYS\",\"fromDate\":\"2026-07-24\",\"toDate\":\"2026-07-31\"}','24-07-2026 to 31-07-2026','2026-07-31 10:04:04'),(25,'acme','dcrreport','DCR Report','{\"divisionOid\":\"\",\"routeOid\":\"\",\"areaOid\":\"\",\"employeeOid\":\"\",\"workType\":\"\",\"quickRange\":\"LAST_7_DAYS\",\"fromDate\":\"2026-07-01\",\"toDate\":\"2026-07-22\"}','01-07-2026 to 22-07-2026','2026-07-31 10:01:15'),(26,'acme','dcrreport','DCR Report','{\"divisionOid\":\"\",\"routeOid\":\"\",\"areaOid\":\"\",\"employeeOid\":\"\",\"workType\":\"\",\"quickRange\":\"LAST_1_MONTH\",\"fromDate\":\"2026-07-01\",\"toDate\":\"2026-07-31\"}','01-07-2026 to 31-07-2026','2026-07-31 10:04:07'),(27,'acme','dcrreport','DCR Report','{\"divisionOid\":\"\",\"routeOid\":\"\",\"areaOid\":\"\",\"employeeOid\":\"\",\"workType\":\"\",\"quickRange\":\"LAST_6_MONTHS\",\"fromDate\":\"2026-01-31\",\"toDate\":\"2026-07-31\"}','31-01-2026 to 31-07-2026','2026-08-01 05:38:17'),(28,'acme','dcrreport','DCR Report','{\"divisionOid\":\"\",\"routeOid\":\"\",\"areaOid\":\"\",\"employeeOid\":\"\",\"workType\":\"\",\"quickRange\":\"LAST_1_YEAR\",\"fromDate\":\"2025-07-31\",\"toDate\":\"2026-07-31\"}','31-07-2025 to 31-07-2026','2026-07-31 10:04:11'),(29,'acme','dcrreport','DCR Report','{\"divisionOid\":\"\",\"routeOid\":\"\",\"areaOid\":\"\",\"employeeOid\":\"\",\"workType\":\"\",\"quickRange\":\"CUSTOM_RANGE\",\"fromDate\":\"\",\"toDate\":\"\"}','All records','2026-09-09 11:25:54'),(30,'acme','smoketest','Smoke Test','{\"x\":1}','test run','2026-08-01 09:16:03'),(31,'acme','dcrreport','DCR Report','{\"divisionOid\":\"\",\"routeOid\":\"\",\"areaOid\":\"3\",\"employeeOid\":\"1\",\"workType\":\"Working\",\"quickRange\":\"LAST_7_DAYS\",\"fromDate\":\"2026-08-31\",\"toDate\":\"2026-09-07\"}','Area: Adajan · Employee: Acme Admin · Work: Working · 31-08-2026 to 07-09-2026','2026-09-07 13:27:18'),(32,'acme','dcrreport','DCR Report','{\"divisionOid\":\"2\",\"routeOid\":\"3\",\"areaOid\":\"3\",\"employeeOid\":\"5\",\"workType\":\"Leave\",\"quickRange\":\"LAST_6_MONTHS\",\"fromDate\":\"2026-03-08\",\"toDate\":\"2026-09-08\"}','Division: Onco Division · Route: Jaipur Beat · Area: Adajan · Employee: Acme Rep 2 · Work: Leave · 08-03-2026 to 08-09-2026','2026-09-08 07:30:35'),(33,'acme','dcrreport','DCR Report','{\"divisionOid\":\"1\",\"routeOid\":\"1\",\"areaOid\":\"3\",\"employeeOid\":\"\",\"workType\":\"\",\"quickRange\":\"CUSTOM_RANGE\",\"fromDate\":\"\",\"toDate\":\"\"}','Division: General Division · Route: Ahmedabad City Beat · Area: Adajan','2026-09-08 12:10:06'),(34,'acme','dcrreport','DCR Report','{\"divisionOid\":\"\",\"routeOid\":\"\",\"areaOid\":\"\",\"empId\":\"\",\"workType\":\"\",\"quickRange\":\"CUSTOM_RANGE\",\"fromDate\":\"\",\"toDate\":\"\"}','All records','2026-10-08 10:02:30'),(35,'acme','dcrreport','DCR Report','{\"mode\":\"month\",\"month\":\"2026-11\",\"from\":\"\",\"to\":\"\",\"state\":\"\",\"hq\":\"\",\"des\":\"\",\"emp\":\"\",\"status\":\"\",\"source\":\"\",\"absent\":true}','01-11-2026 to 30-11-2026 · 14 employees · 4 DCR · 114 absent','2026-11-11 11:34:10'),(36,'acme','dcrreport','DCR Report','{\"mode\":\"month\",\"month\":\"2026-10\",\"from\":\"\",\"to\":\"\",\"state\":\"\",\"hq\":\"\",\"des\":\"\",\"emp\":\"\",\"status\":\"\",\"source\":\"\",\"absent\":true}','01-10-2026 to 31-10-2026 · 13 employees · 0 DCR · 344 absent','2026-11-09 16:11:29'),(37,'prince','dcrreport','DCR Report','{\"mode\":\"month\",\"month\":\"2026-11\",\"from\":\"\",\"to\":\"\",\"state\":\"\",\"hq\":\"\",\"des\":\"\",\"emp\":\"\",\"status\":\"\",\"source\":\"\",\"absent\":true}','01-11-2026 to 30-11-2026 · 1 employees · 2 DCR · 7 absent','2026-11-10 07:56:52'),(38,'acme','dcrreport','DCR Report','{\"mode\":\"month\",\"month\":\"\",\"from\":\"\",\"to\":\"\",\"state\":\"\",\"hq\":\"\",\"des\":\"\",\"emp\":\"\",\"status\":\"\",\"source\":\"\",\"absent\":true}','01-11-2026 to 11-11-2026 · 14 employees · 4 DCR · 114 absent','2026-11-11 11:26:55'),(39,'acme','attendancereport','Attendance Report','{\"mode\":\"month\",\"month\":\"2026-11\",\"from\":\"\",\"to\":\"\",\"state\":\"\",\"hq\":\"\",\"des\":\"\",\"emp\":\"\",\"status\":\"\"}','01-11-2026 to 30-11-2026 · 14 employees','2026-11-11 12:21:06'),(40,'acme','attendancereport','Attendance Report','{\"mode\":\"range\",\"month\":\"2026-11\",\"from\":\"2026-11-01\",\"to\":\"2026-11-11\",\"state\":\"\",\"hq\":\"\",\"des\":\"\",\"emp\":\"\",\"status\":\"\"}','01-11-2026 to 11-11-2026 · 14 employees','2026-11-11 11:30:27'),(41,'acme','calendarreport','Calendar Report','{\"month\":\"2026-11\",\"state\":\"\",\"hq\":\"\",\"des\":\"\",\"emp\":\"\",\"view\":\"state\"}','November 2026 · 14 employees · State wise','2026-11-11 11:52:29'),(42,'acme','calendarreport','Calendar Report','{\"month\":\"2026-10\",\"state\":\"\",\"hq\":\"\",\"des\":\"\",\"emp\":\"\",\"view\":\"emp\"}','October 2026 · 13 employees · Employee wise','2026-11-11 11:52:05'),(43,'acme','calendarreport','Calendar Report','{\"month\":\"2026-11\",\"state\":\"\",\"hq\":\"\",\"des\":\"\",\"emp\":\"\",\"view\":\"emp\"}','November 2026 · 14 employees · Employee wise','2026-11-11 11:52:10'),(44,'acme','calendarreport','Calendar Report','{\"month\":\"2026-11\",\"state\":\"\",\"hq\":\"\",\"des\":\"\",\"emp\":\"\",\"view\":\"des\"}','November 2026 · 14 employees · Designation wise','2026-11-11 11:52:18'),(45,'acme','calendarreport','Calendar Report','{\"month\":\"2026-11\",\"state\":\"\",\"hq\":\"\",\"des\":\"\",\"emp\":\"ACM217\",\"view\":\"state\"}','November 2026 · 0 employees · State wise','2026-11-13 07:26:37'),(46,'acme','calendarreport','Calendar Report','{\"month\":\"2026-11\",\"state\":\"\",\"hq\":\"\",\"des\":\"\",\"emp\":\"ACM205\",\"view\":\"state\"}','November 2026 · 1 employees · State wise','2026-11-13 07:27:12'),(47,'prince','attendancereport','Attendance Report','{\"mode\":\"month\",\"month\":\"2026-11\",\"from\":\"\",\"to\":\"\",\"state\":\"\",\"hq\":\"\",\"des\":\"\",\"emp\":\"\",\"status\":\"\"}','01-11-2026 to 30-11-2026 · 1 employees','2026-11-13 07:20:31');

/*Table structure for table `route` */

DROP TABLE IF EXISTS `route`;

CREATE TABLE `route` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `route_code` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `route_name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `division_oid` bigint DEFAULT NULL,
  `zone_oid` bigint DEFAULT NULL,
  `state_oid` bigint DEFAULT NULL,
  `hq_oid` bigint DEFAULT NULL,
  `distance_km` decimal(8,2) DEFAULT NULL,
  `description` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Y',
  `created_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_route_code` (`route_code`),
  KEY `ix_route_status` (`status`),
  KEY `ix_route_hq` (`hq_oid`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `route` */

insert  into `route`(`oid`,`route_code`,`route_name`,`division_oid`,`zone_oid`,`state_oid`,`hq_oid`,`distance_km`,`description`,`status`,`created_on`,`updated_on`) values (1,'RT-AHM-01','Ahmedabad City Beat',1,1,1,1,'14.00','Ahmedabad core beat','Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(2,'RT-SUR-01','Surat Beat',1,1,1,2,'20.00','Surat textile belt','Y','2026-07-18 20:41:43','2026-07-18 20:41:43'),(3,'RT-JAI-01','Jaipur Beat',2,2,2,3,'25.00','Jaipur pink city beat','Y','2026-07-18 20:41:43','2026-07-18 20:41:43');

/*Table structure for table `route_area_map` */

DROP TABLE IF EXISTS `route_area_map`;

CREATE TABLE `route_area_map` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `route_oid` bigint NOT NULL,
  `area_oid` bigint NOT NULL,
  `visit_sequence` int DEFAULT '0',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Y',
  `created_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_route_area` (`route_oid`,`area_oid`),
  KEY `ix_ram_route` (`route_oid`),
  KEY `ix_ram_area` (`area_oid`),
  CONSTRAINT `fk_ram_area` FOREIGN KEY (`area_oid`) REFERENCES `area_master` (`oid`),
  CONSTRAINT `fk_ram_route` FOREIGN KEY (`route_oid`) REFERENCES `route` (`oid`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `route_area_map` */

insert  into `route_area_map`(`oid`,`route_oid`,`area_oid`,`visit_sequence`,`status`,`created_on`) values (1,1,1,1,'Y','2026-07-18 20:41:43'),(2,1,2,2,'Y','2026-07-18 20:41:43'),(3,2,3,1,'Y','2026-07-18 20:41:43'),(4,3,4,1,'Y','2026-07-18 20:41:43'),(5,3,1,2,'Y','2026-07-18 20:41:43');

/*Table structure for table `salutation_master` */

DROP TABLE IF EXISTS `salutation_master`;

CREATE TABLE `salutation_master` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `salutation` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'saved as text where used, e.g. Dr.',
  `display_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `created_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `updated_by` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_salutation` (`salutation`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `salutation_master` */

insert  into `salutation_master`(`id`,`salutation`,`display_order`,`is_active`,`created_at`,`created_by`,`updated_at`,`updated_by`) values (1,'Dr.',1,1,'2026-10-19 14:02:11','seed','2026-10-19 14:02:11',NULL),(2,'Mr.',2,1,'2026-10-19 14:02:11','seed','2026-10-19 14:02:11',NULL),(3,'Mrs.',3,1,'2026-10-19 14:02:11','seed','2026-10-19 14:02:11',NULL),(4,'Ms.',4,1,'2026-10-19 14:02:11','seed','2026-10-19 14:02:11',NULL),(5,'Miss',5,1,'2026-10-19 14:02:11','seed','2026-10-19 14:02:11',NULL),(6,'Prof.',6,1,'2026-10-19 14:02:11','seed','2026-10-19 14:02:11',NULL);

/*Table structure for table `speciality_master` */

DROP TABLE IF EXISTS `speciality_master`;

CREATE TABLE `speciality_master` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `speciality_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `speciality_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `icon` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime DEFAULT NULL,
  `created_by` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `updated_by` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_speciality_master_code` (`speciality_code`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `speciality_master` */

insert  into `speciality_master`(`oid`,`speciality_code`,`speciality_name`,`description`,`icon`,`status`,`created_at`,`created_by`,`updated_at`,`updated_by`) values (1,'SPEC-CARD','Cardiology','Heart specialists','heart-pulse',1,'2026-07-28 15:21:41','system','2026-07-28 15:21:41','system'),(2,'SPEC-ORTHO','Orthopedics','Bone & joint','bandaid',1,'2026-07-28 15:21:41','system','2026-07-28 15:21:41','system'),(3,'SPEC-NEURO','Neurology','Nervous system','activity',1,'2026-07-28 15:21:41','system','2026-07-28 15:21:41','system'),(4,'SPEC-GEN','General Medicine','General practice','clipboard2-pulse',1,'2026-07-28 15:21:41','system','2026-07-28 15:21:41','system');

/*Table structure for table `sponsorship_type_master` */

DROP TABLE IF EXISTS `sponsorship_type_master`;

CREATE TABLE `sponsorship_type_master` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `sponsorship_type_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `sponsorship_type_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `short_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `display_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_sponsorship_type_code` (`sponsorship_type_code`),
  UNIQUE KEY `uk_sponsorship_type_name` (`sponsorship_type_name`),
  KEY `idx_active` (`is_active`),
  KEY `idx_display_order` (`display_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `sponsorship_type_master` */

/*Table structure for table `state_master` */

DROP TABLE IF EXISTS `state_master`;

CREATE TABLE `state_master` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `state_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `state_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `country_oid` bigint DEFAULT NULL,
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Y',
  `created_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_state_code` (`state_code`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `state_master` */

insert  into `state_master`(`oid`,`state_code`,`state_name`,`country_oid`,`status`,`created_on`) values (1,'GJ','Gujarat',1,'Y','2026-07-18 20:41:43'),(2,'RJ','Rajasthan',1,'Y','2026-07-18 20:41:43'),(3,'MP','Madhya Pradesh',1,'Y','2026-07-18 20:41:43');

/*Table structure for table `tour_child` */

DROP TABLE IF EXISTS `tour_child`;

CREATE TABLE `tour_child` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tour_main` bigint unsigned NOT NULL COMMENT '-> tour_emp_parent',
  `tour_date` date NOT NULL,
  `worktype_code` varchar(30) NOT NULL COMMENT 'app_dcr_worktype day type, e.g. WORKING / LEAVE',
  `stay_area_id` bigint DEFAULT NULL COMMENT 'night stay area (area_master.oid), if staying',
  `tour_remark` varchar(250) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_tour_day` (`tour_main`,`tour_date`),
  KEY `ix_tour_child_date` (`tour_date`),
  CONSTRAINT `fk_tc_parent` FOREIGN KEY (`tour_main`) REFERENCES `tour_emp_parent` (`tour_main`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `tour_child` */

insert  into `tour_child`(`id`,`tour_main`,`tour_date`,`worktype_code`,`stay_area_id`,`tour_remark`,`created_at`,`updated_at`) values (2,1,'2026-11-09','WORKING',NULL,'Test','2026-11-09 20:25:07',NULL),(4,1,'2026-11-11','LEAVE',NULL,'Leave','2026-11-09 20:25:45',NULL),(5,1,'2026-11-12','ATTENDANCE',NULL,'Attendance','2026-11-09 20:25:58',NULL),(6,1,'2026-11-13','WORKING',NULL,NULL,'2026-11-09 20:26:24',NULL),(7,1,'2026-11-14','WORKING',NULL,NULL,'2026-11-09 20:27:43',NULL),(8,1,'2026-11-15','WORKING',NULL,NULL,'2026-11-09 20:28:24',NULL),(9,1,'2026-11-16','WORKING',NULL,NULL,'2026-11-09 20:30:12',NULL),(10,1,'2026-11-17','WORKING',NULL,NULL,'2026-11-09 20:30:33',NULL),(11,1,'2026-11-18','ATTENDANCE',NULL,'dfsdfsdf','2026-11-09 20:30:38',NULL),(12,1,'2026-11-19','PNR_DAY',NULL,'sdfsfsdf','2026-11-09 20:30:42',NULL),(13,1,'2026-11-20','WORKING',NULL,NULL,'2026-11-09 20:30:45',NULL),(14,1,'2026-11-21','WORKING',NULL,NULL,'2026-11-09 20:30:49',NULL),(15,1,'2026-11-22','WORKING',NULL,NULL,'2026-11-09 20:30:53',NULL),(16,1,'2026-11-23','WORKING',NULL,NULL,'2026-11-09 20:30:57',NULL),(17,1,'2026-11-24','WORKING',NULL,NULL,'2026-11-09 20:31:00',NULL),(18,1,'2026-11-25','WORKING',NULL,NULL,'2026-11-09 20:31:03',NULL),(19,1,'2026-11-26','WORKING',NULL,NULL,'2026-11-09 20:31:06',NULL),(20,1,'2026-11-27','WORKING',NULL,NULL,'2026-11-09 20:31:09',NULL),(21,1,'2026-11-28','WORKING',NULL,NULL,'2026-11-09 20:31:11',NULL),(22,1,'2026-11-29','WORKING',NULL,NULL,'2026-11-09 20:31:14',NULL),(23,1,'2026-11-30','WORKING',NULL,NULL,'2026-11-09 20:31:18',NULL),(24,1,'2026-11-10','WORKING',NULL,NULL,'2026-11-09 21:05:05',NULL),(25,2,'2026-11-13','WORKING',14,NULL,'2026-11-13 12:46:00',NULL);

/*Table structure for table `tour_emp_approval_log` */

DROP TABLE IF EXISTS `tour_emp_approval_log`;

CREATE TABLE `tour_emp_approval_log` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tour_main` bigint unsigned NOT NULL,
  `step` varchar(20) NOT NULL COMMENT 'REQUEST / MANAGER / FINAL / AUTO / ADMIN',
  `action` varchar(20) NOT NULL COMMENT 'REQUESTED / APPROVED / REJECTED',
  `status_after` varchar(20) NOT NULL,
  `remarks` varchar(255) DEFAULT NULL,
  `by_emp_id` varchar(40) DEFAULT NULL,
  `by_name` varchar(150) DEFAULT NULL,
  `by_designation` varchar(100) DEFAULT NULL,
  `at_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_tour_log` (`tour_main`),
  CONSTRAINT `fk_tl_parent` FOREIGN KEY (`tour_main`) REFERENCES `tour_emp_parent` (`tour_main`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `tour_emp_approval_log` */

insert  into `tour_emp_approval_log`(`id`,`tour_main`,`step`,`action`,`status_after`,`remarks`,`by_emp_id`,`by_name`,`by_designation`,`at_time`) values (1,1,'REQUEST','REQUESTED','PENDING_MANAGER',NULL,'ACM205','Prince',NULL,'2026-11-09 20:31:22'),(2,1,'EDIT','EDITED','PENDING_MANAGER','Changed 2026-11-10 (work type WORKING)','ACME001','Super Admin','Super Admin','2026-11-09 21:05:05'),(3,1,'FINAL','APPROVED','APPROVED',NULL,'ACME001','Super Admin','Super Admin','2026-11-09 21:05:10');

/*Table structure for table `tour_emp_area` */

DROP TABLE IF EXISTS `tour_emp_area`;

CREATE TABLE `tour_emp_area` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tour_main` bigint unsigned NOT NULL,
  `tour_date` date NOT NULL,
  `area_id` bigint NOT NULL COMMENT 'area_master.oid planned for the day',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_tour_area` (`tour_main`,`tour_date`,`area_id`),
  KEY `ix_tour_area_date` (`tour_date`),
  CONSTRAINT `fk_ta_parent` FOREIGN KEY (`tour_main`) REFERENCES `tour_emp_parent` (`tour_main`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=59 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `tour_emp_area` */

insert  into `tour_emp_area`(`id`,`tour_main`,`tour_date`,`area_id`) values (4,1,'2026-11-09',11),(5,1,'2026-11-09',14),(50,1,'2026-11-10',11),(52,1,'2026-11-10',13),(51,1,'2026-11-10',14),(9,1,'2026-11-13',10),(10,1,'2026-11-13',12),(11,1,'2026-11-14',11),(13,1,'2026-11-14',13),(12,1,'2026-11-14',14),(15,1,'2026-11-15',10),(14,1,'2026-11-15',12),(16,1,'2026-11-15',13),(20,1,'2026-11-16',10),(17,1,'2026-11-16',11),(21,1,'2026-11-16',12),(19,1,'2026-11-16',13),(18,1,'2026-11-16',14),(22,1,'2026-11-17',13),(23,1,'2026-11-17',14),(24,1,'2026-11-20',13),(25,1,'2026-11-20',14),(27,1,'2026-11-21',10),(26,1,'2026-11-21',12),(28,1,'2026-11-21',13),(29,1,'2026-11-22',10),(31,1,'2026-11-22',13),(30,1,'2026-11-22',14),(34,1,'2026-11-23',11),(32,1,'2026-11-23',13),(33,1,'2026-11-23',14),(35,1,'2026-11-24',13),(36,1,'2026-11-24',14),(38,1,'2026-11-25',10),(37,1,'2026-11-25',12),(39,1,'2026-11-25',14),(41,1,'2026-11-26',11),(40,1,'2026-11-26',13),(42,1,'2026-11-27',13),(43,1,'2026-11-27',14),(44,1,'2026-11-28',11),(45,1,'2026-11-28',13),(46,1,'2026-11-29',10),(47,1,'2026-11-29',14),(49,1,'2026-11-30',10),(48,1,'2026-11-30',14),(56,2,'2026-11-13',1),(58,2,'2026-11-13',2),(53,2,'2026-11-13',3),(55,2,'2026-11-13',4),(54,2,'2026-11-13',11),(57,2,'2026-11-13',14);

/*Table structure for table `tour_emp_change_log` */

DROP TABLE IF EXISTS `tour_emp_change_log`;

CREATE TABLE `tour_emp_change_log` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tour_main` bigint unsigned NOT NULL COMMENT '-> tour_emp_parent',
  `tour_date` date NOT NULL COMMENT 'the planned date that was changed',
  `change_action` varchar(10) NOT NULL COMMENT 'ADDED (day was empty) / CHANGED / REMOVED',
  `changed_by` varchar(40) NOT NULL COMMENT 'manager / admin who changed it while approving',
  `changed_by_name` varchar(150) DEFAULT NULL,
  `changed_by_designation` varchar(100) DEFAULT NULL,
  `changed_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `summary` json DEFAULT NULL COMMENT 'lines: + added, - removed, ~ changed (work type, areas, clients, visit with, stay, remark)',
  `before_day` json DEFAULT NULL COMMENT 'the day before the change',
  `after_day` json DEFAULT NULL COMMENT 'the day after the change',
  PRIMARY KEY (`id`),
  KEY `ix_tcl_plan_date` (`tour_main`,`tour_date`),
  CONSTRAINT `fk_tcg_parent` FOREIGN KEY (`tour_main`) REFERENCES `tour_emp_parent` (`tour_main`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='what a manager / admin changed on a date of a submitted plan: who, when, before and after';

/*Data for the table `tour_emp_change_log` */

insert  into `tour_emp_change_log`(`id`,`tour_main`,`tour_date`,`change_action`,`changed_by`,`changed_by_name`,`changed_by_designation`,`changed_at`,`summary`,`before_day`,`after_day`) values (1,1,'2026-11-10','CHANGED','ACME001','Super Admin','Super Admin','2026-11-09 21:05:05','[\"+ Client added: Client Bopal 2 (MD-CLIENT-MD-A2-2)\"]','{\"stay\": null, \"areas\": [\"Bopal [Urban]\", \"Sanand [Semi-Urban]\", \"Vaishali Nagar [Urban]\"], \"remark\": null, \"clients\": [\"Client Bopal 1 (MD-CLIENT-MD-A2-1)\", \"Party Bopal 1 (MD-PARTY-MD-A2-1)\", \"Party Sanand 1 (MD-PARTY-MD-A5-1)\", \"Party Sanand 2 (MD-PARTY-MD-A5-2)\"], \"worktype\": \"WORKING\", \"visitWith\": []}','{\"stay\": null, \"areas\": [\"Bopal [Urban]\", \"Sanand [Semi-Urban]\", \"Vaishali Nagar [Urban]\"], \"remark\": null, \"clients\": [\"Client Bopal 1 (MD-CLIENT-MD-A2-1)\", \"Client Bopal 2 (MD-CLIENT-MD-A2-2)\", \"Party Bopal 1 (MD-PARTY-MD-A2-1)\", \"Party Sanand 1 (MD-PARTY-MD-A5-1)\", \"Party Sanand 2 (MD-PARTY-MD-A5-2)\"], \"worktype\": \"WORKING\", \"visitWith\": []}');

/*Table structure for table `tour_emp_clients` */

DROP TABLE IF EXISTS `tour_emp_clients`;

CREATE TABLE `tour_emp_clients` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tour_main` bigint unsigned NOT NULL,
  `tour_date` date NOT NULL,
  `area_id` bigint NOT NULL COMMENT 'the planned area this client was picked under',
  `client_id` bigint NOT NULL COMMENT 'client_master.id (client / retailer / party)',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_tour_client` (`tour_main`,`tour_date`,`client_id`),
  KEY `ix_tour_client_date` (`tour_date`),
  CONSTRAINT `fk_tcl_parent` FOREIGN KEY (`tour_main`) REFERENCES `tour_emp_parent` (`tour_main`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=39 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `tour_emp_clients` */

insert  into `tour_emp_clients`(`id`,`tour_main`,`tour_date`,`area_id`,`client_id`) values (8,1,'2026-11-13',10,22),(9,1,'2026-11-13',10,25),(10,1,'2026-11-13',10,27),(11,1,'2026-11-13',10,24),(12,1,'2026-11-14',13,41),(13,1,'2026-11-14',13,44),(14,1,'2026-11-14',13,42),(15,1,'2026-11-14',13,45),(16,1,'2026-11-14',13,40),(17,1,'2026-11-14',13,43),(18,1,'2026-11-16',11,31),(19,1,'2026-11-16',11,28),(20,1,'2026-11-16',12,38),(21,1,'2026-11-16',12,35),(22,1,'2026-11-16',12,39),(23,1,'2026-11-16',12,36),(24,1,'2026-11-16',12,37),(25,1,'2026-11-16',12,34),(26,1,'2026-11-16',10,26),(27,1,'2026-11-16',10,23),(28,1,'2026-11-16',10,27),(29,1,'2026-11-16',10,24),(30,1,'2026-11-16',10,25),(31,1,'2026-11-16',10,22),(32,1,'2026-11-17',13,43),(33,1,'2026-11-17',13,40),(34,1,'2026-11-10',11,31),(35,1,'2026-11-10',11,32),(36,1,'2026-11-10',14,50),(37,1,'2026-11-10',14,47),(38,1,'2026-11-10',11,28);

/*Table structure for table `tour_emp_delete_log` */

DROP TABLE IF EXISTS `tour_emp_delete_log`;

CREATE TABLE `tour_emp_delete_log` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tour_main` bigint unsigned NOT NULL COMMENT 'id of the deleted plan (tour_emp_parent.tour_main) - no foreign key, the plan is gone',
  `emp_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'whose plan it was',
  `emp_name` varchar(150) DEFAULT NULL,
  `tour_year` smallint unsigned NOT NULL,
  `tour_month` tinyint unsigned NOT NULL,
  `status_at_delete` varchar(20) NOT NULL COMMENT 'DRAFT / PENDING_MANAGER / PENDING_ADMIN / APPROVED / REJECTED when it was deleted',
  `planned_days` int NOT NULL DEFAULT '0',
  `deleted_by` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'manager / admin who deleted it',
  `deleted_by_name` varchar(150) DEFAULT NULL,
  `deleted_by_designation` varchar(100) DEFAULT NULL,
  `deleted_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'when',
  `reason` varchar(255) NOT NULL COMMENT 'why (required)',
  `snapshot` json DEFAULT NULL COMMENT 'the whole plan as it was: days, areas, clients, visit with, approval trail',
  PRIMARY KEY (`id`),
  KEY `ix_tdl_emp` (`emp_id`,`tour_year`,`tour_month`),
  KEY `ix_tdl_when` (`deleted_at`),
  KEY `ix_tdl_by` (`deleted_by`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='record of every tour plan that was deleted: who, when, why, and what it contained';

/*Data for the table `tour_emp_delete_log` */

/*Table structure for table `tour_emp_parent` */

DROP TABLE IF EXISTS `tour_emp_parent`;

CREATE TABLE `tour_emp_parent` (
  `tour_main` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT 'plan id',
  `emp_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'whose plan',
  `tour_year` smallint unsigned NOT NULL,
  `tour_month` tinyint unsigned NOT NULL COMMENT '1-12',
  `designation_id` int DEFAULT NULL COMMENT 'designation when the plan was made (promotion-proof)',
  `manager_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT 'immediate manager when the plan was made',
  `month_goal` text COMMENT 'goal of the month',
  `approval_status` varchar(20) NOT NULL DEFAULT 'DRAFT' COMMENT 'DRAFT / PENDING_MANAGER / PENDING_ADMIN / APPROVED / REJECTED',
  `add_requested_by` varchar(40) DEFAULT NULL COMMENT 'who submitted it',
  `submitted_at` datetime DEFAULT NULL,
  `manager_approved_by` varchar(40) DEFAULT NULL,
  `manager_approved_on` datetime DEFAULT NULL,
  `approved_by` varchar(40) DEFAULT NULL COMMENT 'final approver',
  `approved_on` datetime DEFAULT NULL,
  `rejected_by` varchar(40) DEFAULT NULL,
  `rejected_on` datetime DEFAULT NULL,
  `reject_reason` varchar(255) DEFAULT NULL,
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(40) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`tour_main`),
  UNIQUE KEY `uq_tour_emp_month` (`emp_id`,`tour_year`,`tour_month`),
  KEY `ix_tour_status` (`approval_status`,`tour_year`,`tour_month`),
  KEY `ix_tour_manager` (`manager_id`,`tour_year`,`tour_month`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `tour_emp_parent` */

insert  into `tour_emp_parent`(`tour_main`,`emp_id`,`tour_year`,`tour_month`,`designation_id`,`manager_id`,`month_goal`,`approval_status`,`add_requested_by`,`submitted_at`,`manager_approved_by`,`manager_approved_on`,`approved_by`,`approved_on`,`rejected_by`,`rejected_on`,`reject_reason`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,'ACM205',2026,11,NULL,'ACM208','Achieve more tahn client','APPROVED','ACM205','2026-11-09 15:01:22','ACME001','2026-11-09 15:35:10','ACME001','2026-11-09 15:35:10',NULL,NULL,NULL,'ACM205','2026-11-09 20:22:04','ACME001','2026-11-09 21:05:10'),(2,'ACME001',2026,11,13,NULL,NULL,'DRAFT',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'ACME001','2026-11-13 12:46:00','ACME001','2026-11-13 12:46:00');

/*Table structure for table `tour_emp_visit_with` */

DROP TABLE IF EXISTS `tour_emp_visit_with`;

CREATE TABLE `tour_emp_visit_with` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tour_main` bigint unsigned NOT NULL,
  `tour_date` date NOT NULL,
  `visit_with_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'emp_id of the senior / junior planned to work with',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_tour_with` (`tour_main`,`tour_date`,`visit_with_id`),
  KEY `ix_tour_with_date` (`tour_date`),
  CONSTRAINT `fk_tw_parent` FOREIGN KEY (`tour_main`) REFERENCES `tour_emp_parent` (`tour_main`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `tour_emp_visit_with` */

insert  into `tour_emp_visit_with`(`id`,`tour_main`,`tour_date`,`visit_with_id`) values (2,1,'2026-11-14','ACM208'),(3,1,'2026-11-15','ACM208'),(4,1,'2026-11-16','ACM208');

/*Table structure for table `travel_type_master` */

DROP TABLE IF EXISTS `travel_type_master`;

CREATE TABLE `travel_type_master` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `travel_type_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `travel_type_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `short_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `display_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_travel_type_code` (`travel_type_code`),
  UNIQUE KEY `uk_travel_type_name` (`travel_type_name`),
  KEY `idx_active` (`is_active`),
  KEY `idx_display_order` (`display_order`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `travel_type_master` */

insert  into `travel_type_master`(`id`,`travel_type_code`,`travel_type_name`,`short_name`,`description`,`display_order`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,'TOUR','Tour','Tour',NULL,1,1,'ACME001','2026-10-08 10:35:26','ACME001','2026-10-08 10:35:26'),(2,'Bus','Bus','Bus',NULL,2,1,'ACME001','2026-10-08 10:35:36','ACME001','2026-10-08 10:35:36');

/*Table structure for table `treatment_master` */

DROP TABLE IF EXISTS `treatment_master`;

CREATE TABLE `treatment_master` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `treatment_type` varchar(40) NOT NULL COMMENT 'group, e.g. Therapy / Procedure',
  `treatment_name` varchar(100) NOT NULL,
  `sort_order` smallint NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_treatment` (`treatment_type`,`treatment_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `treatment_master` */

/*Table structure for table `user_menu_favorite` */

DROP TABLE IF EXISTS `user_menu_favorite`;

CREATE TABLE `user_menu_favorite` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `menu_item_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_user_menu_favorite` (`username`,`menu_item_id`),
  KEY `idx_umf_user` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `user_menu_favorite` */

insert  into `user_menu_favorite`(`id`,`username`,`menu_item_id`) values (9,'acme',2),(8,'acme',10);

/*Table structure for table `user_preference` */

DROP TABLE IF EXISTS `user_preference`;

CREATE TABLE `user_preference` (
  `username` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nav_layout` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'vertical',
  `theme_mode` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'light',
  `preset` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'default',
  `font_scale` varchar(8) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '1.0',
  `density` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'comfortable',
  `sidebar_collapsed` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `user_preference` */

/*Table structure for table `user_theme_token` */

DROP TABLE IF EXISTS `user_theme_token`;

CREATE TABLE `user_theme_token` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mode` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token_key` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token_value` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_user_theme_token` (`username`,`mode`,`token_key`),
  KEY `idx_user_theme_token_user` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `user_theme_token` */

/*Table structure for table `visit_priority_master` */

DROP TABLE IF EXISTS `visit_priority_master`;

CREATE TABLE `visit_priority_master` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'row id',
  `priority_name` varchar(30) NOT NULL COMMENT 'shown and stored on the visit',
  `sort_order` smallint NOT NULL DEFAULT '0' COMMENT 'order in the dropdown',
  `is_active` tinyint(1) NOT NULL DEFAULT '1' COMMENT '1 = offered',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_priority` (`priority_name`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Data for the table `visit_priority_master` */

insert  into `visit_priority_master`(`id`,`priority_name`,`sort_order`,`is_active`) values (1,'LOW',1,1),(2,'MEDIUM',2,1),(3,'HIGH',3,1);

/*Table structure for table `visit_type_master` */

DROP TABLE IF EXISTS `visit_type_master`;

CREATE TABLE `visit_type_master` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `type_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `type_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `client_type_id` bigint DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_visit_type_master_code` (`type_code`),
  KEY `idx_visit_type_client_type` (`client_type_id`),
  CONSTRAINT `fk_visit_type_client_type` FOREIGN KEY (`client_type_id`) REFERENCES `client_type` (`oid`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `visit_type_master` */

insert  into `visit_type_master`(`oid`,`type_code`,`type_name`,`client_type_id`,`is_active`) values (4,'Visit','Visit',1,1);

/*Table structure for table `weekly_off_assignment` */

DROP TABLE IF EXISTS `weekly_off_assignment`;

CREATE TABLE `weekly_off_assignment` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `rule_id` int unsigned NOT NULL COMMENT '-> weekly_off_rule.id',
  `target_type` varchar(5) NOT NULL COMMENT 'STATE / HQ / EMP',
  `target_value` varchar(40) NOT NULL COMMENT 'state oid / hq oid / emp_id',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_wo_target` (`rule_id`,`target_type`,`target_value`),
  KEY `ix_wo_target` (`target_type`,`target_value`),
  CONSTRAINT `fk_woa_rule` FOREIGN KEY (`rule_id`) REFERENCES `weekly_off_rule` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='weekly off rule -> state / HQ / employee';

/*Data for the table `weekly_off_assignment` */

insert  into `weekly_off_assignment`(`id`,`rule_id`,`target_type`,`target_value`) values (5,1,'EMP','ACM205'),(3,1,'EMP','ACM215'),(4,1,'EMP','ACM217'),(1,1,'STATE','1'),(2,1,'STATE','3');

/*Table structure for table `weekly_off_rule` */

DROP TABLE IF EXISTS `weekly_off_rule`;

CREATE TABLE `weekly_off_rule` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'row id',
  `rule_name` varchar(80) DEFAULT NULL COMMENT 'optional label; empty = built from the days, e.g. "3rd Saturday"',
  `weekdays` varchar(30) NOT NULL COMMENT 'comma list of MON,TUE,WED,THU,FRI,SAT,SUN',
  `weeks` varchar(20) NOT NULL DEFAULT 'ALL' COMMENT 'ALL = every week; or a list of 1,2,3,4,5 (nth of the month) and L (last), e.g. "2,4"',
  `remarks` varchar(250) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` varchar(40) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` varchar(40) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='recurring weekly off (3rd Saturday, Saturday + Sunday ...); no row in weekly_off_assignment = everyone';

/*Data for the table `weekly_off_rule` */

insert  into `weekly_off_rule`(`id`,`rule_name`,`weekdays`,`weeks`,`remarks`,`is_active`,`created_by`,`created_at`,`updated_by`,`updated_at`) values (1,NULL,'SAT','3',NULL,1,'ACME001','2026-11-09 21:18:09',NULL,NULL);

/*Table structure for table `zone_master` */

DROP TABLE IF EXISTS `zone_master`;

CREATE TABLE `zone_master` (
  `oid` bigint NOT NULL AUTO_INCREMENT,
  `zone_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `zone_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `division_oid` bigint DEFAULT NULL,
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Y',
  `created_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`oid`),
  UNIQUE KEY `uq_zone_code` (`zone_code`),
  KEY `ix_zone_div` (`division_oid`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Data for the table `zone_master` */

insert  into `zone_master`(`oid`,`zone_code`,`zone_name`,`division_oid`,`status`,`created_on`) values (1,'ZN-W','West Zone',1,'Y','2026-07-18 20:41:43'),(2,'ZN-C','Central Zone',1,'Y','2026-07-18 20:41:43');

/*!50106 set global event_scheduler = 1*/;

/* Event structure for event `ev_auto_holiday_dcr` */

/*!50106 DROP EVENT IF EXISTS `ev_auto_holiday_dcr`*/;

DELIMITER $$

/*!50106 CREATE EVENT `ev_auto_holiday_dcr` ON SCHEDULE EVERY 1 DAY STARTS '2026-11-10 20:00:00' ON COMPLETION PRESERVE ENABLE COMMENT 'every day 8 PM: holiday / weekly-off DCR of the same day' DO CALL sp_auto_holiday_dcr(CURDATE()) */$$
DELIMITER ;

/* Procedure structure for procedure `sp_auto_holiday_dcr` */

/*!50003 DROP PROCEDURE IF EXISTS  `sp_auto_holiday_dcr` */;

DELIMITER $$

/*!50003 CREATE PROCEDURE `sp_auto_holiday_dcr`(IN p_date DATE)
BEGIN
  -- Puts a submitted DCR (work type HOLIDAY / WEEKLY_OFF) for p_date on every employee whose day is a holiday / weekly off AS SET in Holiday Master
  -- (holidays + their state / HQ / employee assignment, the company weekly-off days, the weekly-off rules). Employees who already have a DCR that day are skipped.
  DECLARE v_company VARCHAR(64);
  DECLARE v_week VARCHAR(100);
  DECLARE v_dow VARCHAR(3);
  DECLARE v_nth INT;
  DECLARE v_last INT;
  SET v_company = (SELECT company_code FROM sfa_central.client_details WHERE db_name = DATABASE() LIMIT 1);
  SET v_week = COALESCE((SELECT UPPER(REPLACE(setting_value, ' ', '')) FROM sfa_central.company_setting_master WHERE company_code = v_company AND setting_key = 'weeklyOffDays' LIMIT 1), '');
  SET v_dow = ELT(WEEKDAY(p_date) + 1, 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN');
  SET v_nth = (DAYOFMONTH(p_date) - 1) DIV 7 + 1;
  SET v_last = IF(DAYOFMONTH(p_date) + 7 > DAYOFMONTH(LAST_DAY(p_date)), 1, 0);
  -- 1. holidays (a holiday wins over a weekly off)
  INSERT IGNORE INTO dcr_parent_summary (emp_id, dcr_date, work_type, designation_id, manager_id, remarks, status, submitted_at, submitted_through)
  SELECT e.emp_id, p_date, 'HOLIDAY', e.designation, e.manager_id, LEFT(h.holiday_name, 150), 1, NOW(), 3
  FROM emp_detail e JOIN holiday_master h ON h.holiday_date = p_date AND h.is_active = 1
  WHERE e.is_active = 1 AND COALESCE(e.is_vacant, 0) = 0 AND COALESCE(e.is_office_staff, 0) = 0
    AND (e.date_of_joining IS NULL OR e.date_of_joining <= p_date) AND (e.last_working_date IS NULL OR e.last_working_date >= p_date)
    AND (NOT EXISTS (SELECT 1 FROM holiday_assignment a WHERE a.holiday_id = h.id)
         OR EXISTS (SELECT 1 FROM holiday_assignment a WHERE a.holiday_id = h.id AND (
              (a.target_type = 'EMP' AND a.target_value = e.emp_id COLLATE utf8mb4_0900_ai_ci)
           OR (a.target_type = 'HQ' AND a.target_value = CAST(e.hq_id AS CHAR))
           OR (a.target_type = 'STATE' AND a.target_value = CAST(e.state_id AS CHAR)))))
  ORDER BY h.id DESC;
  -- 2. weekly off: the company days, or a weekly-off rule (nth weekday of the month) that covers the employee
  INSERT IGNORE INTO dcr_parent_summary (emp_id, dcr_date, work_type, designation_id, manager_id, remarks, status, submitted_at, submitted_through)
  SELECT e.emp_id, p_date, 'WEEKLY_OFF', e.designation, e.manager_id, 'Weekly off', 1, NOW(), 3
  FROM emp_detail e
  WHERE e.is_active = 1 AND COALESCE(e.is_vacant, 0) = 0 AND COALESCE(e.is_office_staff, 0) = 0
    AND (e.date_of_joining IS NULL OR e.date_of_joining <= p_date) AND (e.last_working_date IS NULL OR e.last_working_date >= p_date)
    AND (FIND_IN_SET(v_dow, v_week) > 0
         OR EXISTS (SELECT 1 FROM weekly_off_rule r
                    WHERE r.is_active = 1 AND FIND_IN_SET(v_dow, REPLACE(UPPER(r.weekdays), ' ', '')) > 0
                      AND (UPPER(r.weeks) = 'ALL' OR r.weeks = '' OR FIND_IN_SET(v_nth, REPLACE(r.weeks, ' ', '')) > 0 OR (v_last = 1 AND FIND_IN_SET('L', REPLACE(UPPER(r.weeks), ' ', '')) > 0))
                      AND (NOT EXISTS (SELECT 1 FROM weekly_off_assignment a WHERE a.rule_id = r.id)
                           OR EXISTS (SELECT 1 FROM weekly_off_assignment a WHERE a.rule_id = r.id AND (
                                (a.target_type = 'EMP' AND a.target_value = e.emp_id COLLATE utf8mb4_0900_ai_ci)
                             OR (a.target_type = 'HQ' AND a.target_value = CAST(e.hq_id AS CHAR))
                             OR (a.target_type = 'STATE' AND a.target_value = CAST(e.state_id AS CHAR)))))));
END */$$
DELIMITER ;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;
