/* =====================================================================
   reports.sql  --  Telecom Usage & Billing Reporting  (Set 3)
   Dialect : MySQL 8.x / MariaDB 10.5+  (tested on MariaDB 10.11)
   Run     : mysql -u <user> -p < reports.sql
   Tables  : plans, subscribers, call_records, invoices
   Layout  : 0. Schema + sample data
             1. Report parameters
             2. Eight reporting queries (Q1-Q8)
             3. String & date function demo   (Task 2)
             4. NULL behaviour on SUM / AVG   (Task 3)
   Every query carries a PURPOSE and EXPECTED OUTPUT comment (Task 4).
   ===================================================================== */

DROP DATABASE IF EXISTS telecom_reports;
CREATE DATABASE telecom_reports;
USE telecom_reports;

/* ---------------------------------------------------------------------
   0. SCHEMA
   --------------------------------------------------------------------- */
CREATE TABLE plans (
  plan_id          INT PRIMARY KEY,
  plan_name        VARCHAR(40)   NOT NULL,
  monthly_fee      DECIMAL(8,2)  NOT NULL,
  data_limit_mb    INT           NOT NULL,          -- monthly fair-use data cap
  voice_limit_min  INT           NOT NULL
);

CREATE TABLE subscribers (
  subscriber_id    INT PRIMARY KEY,
  msisdn           CHAR(10)      NOT NULL UNIQUE,   -- mobile number
  name             VARCHAR(60)   NOT NULL,
  circle           VARCHAR(30)   NOT NULL,          -- telecom circle / region
  plan_id          INT           NOT NULL,
  activation_date  DATE          NOT NULL,
  status           ENUM('ACTIVE','INACTIVE') NOT NULL,
  FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);

CREATE TABLE call_records (
  call_id          INT PRIMARY KEY,
  subscriber_id    INT           NOT NULL,
  call_start       DATETIME      NOT NULL,
  call_type        ENUM('VOICE','DATA') NOT NULL,
  duration_sec     INT           NULL,              -- NULL = failed / unrecorded
  data_used_mb     DECIMAL(10,1) NULL,              -- NULL = usage not reported
  FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id),
  INDEX ix_call_sub_time (subscriber_id, call_start)
);

CREATE TABLE invoices (
  invoice_id       INT PRIMARY KEY,
  subscriber_id    INT           NOT NULL,
  invoice_no       VARCHAR(30)   NOT NULL,          -- raw, messy: ' INV_202611_42 ', 'inv_202610_9'
  invoice_date     DATE          NOT NULL,
  due_date         DATE          NOT NULL,
  amount           DECIMAL(10,2) NOT NULL,          -- incl. 18% GST
  paid_date        DATE          NULL,              -- NULL = unpaid
  FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id),
  INDEX ix_inv_due (due_date, paid_date)
);

/* ---------------------------------------------------------------------
   SAMPLE DATA  (deterministic: 6 plans, 18 subscribers, 371 usage rows,
   68 invoices).  Notes on what the data deliberately contains:
     * plan 6 'Student 149' has no subscribers
     * subscriber 16 has no usage rows at all; 10 and 13 stopped using in Dec
     * subscriber 17 is INACTIVE and has no invoices
     * some call_records have NULL duration_sec / data_used_mb
     * some invoices are unpaid (paid_date IS NULL) and past due
   --------------------------------------------------------------------- */
INSERT INTO plans VALUES
(1,'Basic 99',99,1024,300),
(2,'Smart 199',199,2048,1000),
(3,'Plus 399',399,5120,3000),
(4,'Max 599',599,15360,9999),
(5,'Lite 49',49,512,100),
(6,'Student 149',149,3072,500);

INSERT INTO subscribers VALUES
(1,'9840000137','Anitha R','Tamil Nadu',1,'2025-02-02','ACTIVE'),
(2,'9840000274','Bala K','Tamil Nadu',2,'2026-03-03','ACTIVE'),
(3,'9840000411','Charan P','Kerala',3,'2024-04-04','ACTIVE'),
(4,'9840000548','Divya S','Karnataka',4,'2025-05-05','ACTIVE'),
(5,'9840000685','Elango M','Delhi',2,'2026-06-06','ACTIVE'),
(6,'9840000822','Fathima Z','Tamil Nadu',3,'2024-07-07','ACTIVE'),
(7,'9840000959','Gokul V','Kerala',1,'2025-08-08','ACTIVE'),
(8,'9840001096','Harini T','Karnataka',2,'2026-09-09','ACTIVE'),
(9,'9840001233','Imran A','Tamil Nadu',5,'2024-10-10','ACTIVE'),
(10,'9840001370','Jaya L','Delhi',3,'2025-11-11','ACTIVE'),
(11,'9840001507','Karthik N','Tamil Nadu',2,'2026-12-12','ACTIVE'),
(12,'9840001644','Lakshmi B','Kerala',1,'2024-01-13','ACTIVE'),
(13,'9840001781','Mohan D','Karnataka',4,'2025-02-14','ACTIVE'),
(14,'9840001918','Nisha G','Delhi',2,'2026-03-15','ACTIVE'),
(15,'9840002055','Omar F','Tamil Nadu',3,'2024-04-16','ACTIVE'),
(16,'9840002192','Priya H','Kerala',5,'2025-05-17','ACTIVE'),
(17,'9840002329','Quincy J','Karnataka',1,'2026-06-18','INACTIVE'),
(18,'9840002466','Ravi C','Tamil Nadu',2,'2024-07-19','ACTIVE');

INSERT INTO call_records VALUES
(1,1,'2026-10-22 13:27:00','VOICE',88,NULL),
(2,1,'2026-10-05 22:02:00','VOICE',668,NULL),
(3,1,'2026-10-17 12:40:00','VOICE',278,NULL),
(4,1,'2026-10-24 20:45:00','VOICE',835,NULL),
(5,1,'2026-10-28 00:42:00','DATA',575,544.3),
(6,1,'2026-10-16 12:23:00','DATA',618,439.7),
(7,1,'2026-10-24 09:54:00','DATA',1233,709.3),
(8,1,'2026-10-21 00:29:00','DATA',1349,599.0),
(9,1,'2026-10-11 21:27:00','DATA',1004,535.5),
(10,1,'2026-11-07 19:55:00','VOICE',560,NULL),
(11,1,'2026-11-05 08:06:00','VOICE',NULL,NULL),
(12,1,'2026-11-18 08:03:00','VOICE',408,NULL),
(13,1,'2026-11-20 09:54:00','VOICE',136,NULL),
(14,1,'2026-11-14 08:26:00','VOICE',625,NULL),
(15,1,'2026-11-02 11:06:00','DATA',1503,468.4),
(16,1,'2026-11-05 21:17:00','DATA',832,877.2),
(17,1,'2026-11-20 21:44:00','DATA',1013,686.9),
(18,1,'2026-12-02 08:09:00','VOICE',565,NULL),
(19,1,'2026-12-04 22:02:00','VOICE',865,NULL),
(20,1,'2026-12-02 07:51:00','VOICE',329,NULL),
(21,1,'2026-12-06 02:18:00','DATA',465,566.1),
(22,1,'2026-12-02 00:54:00','DATA',1514,898.1),
(23,1,'2026-12-09 15:52:00','DATA',778,899.0),
(24,2,'2026-10-01 10:07:00','VOICE',480,NULL),
(25,2,'2026-10-08 16:14:00','VOICE',640,NULL),
(26,2,'2026-10-17 19:25:00','VOICE',353,NULL),
(27,2,'2026-10-23 09:32:00','VOICE',97,NULL),
(28,2,'2026-10-24 11:59:00','VOICE',54,NULL),
(29,2,'2026-10-05 19:15:00','VOICE',235,NULL),
(30,2,'2026-10-11 13:30:00','DATA',567,304.0),
(31,2,'2026-10-17 22:06:00','DATA',332,NULL),
(32,2,'2026-10-07 03:09:00','DATA',1257,242.0),
(33,2,'2026-10-20 21:46:00','DATA',1228,280.8),
(34,2,'2026-11-02 19:31:00','VOICE',457,NULL),
(35,2,'2026-11-24 13:21:00','VOICE',90,NULL),
(36,2,'2026-11-18 07:19:00','VOICE',229,NULL),
(37,2,'2026-11-17 14:52:00','DATA',1315,330.0),
(38,2,'2026-11-09 08:57:00','DATA',1447,481.8),
(39,2,'2026-11-27 15:50:00','DATA',220,354.7),
(40,2,'2026-11-29 01:49:00','DATA',230,475.5),
(41,2,'2026-11-06 19:18:00','DATA',595,405.0),
(42,2,'2026-12-14 07:38:00','VOICE',810,NULL),
(43,2,'2026-12-07 21:18:00','VOICE',NULL,NULL),
(44,2,'2026-12-01 10:53:00','VOICE',NULL,NULL),
(45,2,'2026-12-02 09:08:00','VOICE',686,NULL),
(46,2,'2026-12-03 22:44:00','DATA',844,433.2),
(47,2,'2026-12-07 13:16:00','DATA',1343,321.6),
(48,2,'2026-12-16 20:04:00','DATA',875,367.4),
(49,2,'2026-12-05 22:06:00','DATA',736,366.8),
(50,3,'2026-10-05 22:03:00','VOICE',663,NULL),
(51,3,'2026-10-15 10:28:00','VOICE',258,NULL),
(52,3,'2026-10-23 21:47:00','VOICE',241,NULL),
(53,3,'2026-10-06 09:17:00','VOICE',NULL,NULL),
(54,3,'2026-10-08 13:49:00','VOICE',NULL,NULL),
(55,3,'2026-10-25 21:41:00','DATA',623,1866.7),
(56,3,'2026-10-06 11:36:00','DATA',964,2003.4),
(57,3,'2026-10-17 06:17:00','DATA',563,1959.6),
(58,3,'2026-10-20 04:35:00','DATA',933,1603.8),
(59,3,'2026-11-15 08:19:00','VOICE',691,NULL),
(60,3,'2026-11-28 18:41:00','VOICE',550,NULL),
(61,3,'2026-11-12 18:55:00','VOICE',609,NULL),
(62,3,'2026-11-01 21:21:00','DATA',1644,1682.2),
(63,3,'2026-11-24 00:23:00','DATA',447,1265.2),
(64,3,'2026-11-12 07:37:00','DATA',405,1928.7),
(65,3,'2026-11-19 16:22:00','DATA',961,1731.4),
(66,3,'2026-11-24 00:14:00','DATA',1185,1566.8),
(67,3,'2026-12-06 11:37:00','VOICE',860,NULL),
(68,3,'2026-12-13 19:16:00','VOICE',NULL,NULL),
(69,3,'2026-12-10 20:37:00','VOICE',624,NULL),
(70,3,'2026-12-19 06:03:00','DATA',1045,2146.3),
(71,3,'2026-12-08 04:50:00','DATA',429,1864.4),
(72,3,'2026-12-12 17:31:00','DATA',1392,1575.6),
(73,4,'2026-10-21 19:31:00','VOICE',884,NULL),
(74,4,'2026-10-14 17:26:00','VOICE',541,NULL),
(75,4,'2026-10-10 16:40:00','VOICE',673,NULL),
(76,4,'2026-10-18 15:59:00','VOICE',512,NULL),
(77,4,'2026-10-16 18:44:00','VOICE',634,NULL),
(78,4,'2026-10-30 11:25:00','DATA',1303,3818.8),
(79,4,'2026-10-28 21:15:00','DATA',1339,3841.5),
(80,4,'2026-10-03 02:38:00','DATA',868,4449.0),
(81,4,'2026-11-16 17:52:00','VOICE',NULL,NULL),
(82,4,'2026-11-23 22:16:00','VOICE',272,NULL),
(83,4,'2026-11-17 16:27:00','VOICE',873,NULL),
(84,4,'2026-11-18 08:24:00','VOICE',71,NULL),
(85,4,'2026-11-02 23:45:00','DATA',820,2998.5),
(86,4,'2026-11-14 19:18:00','DATA',219,2234.4),
(87,4,'2026-11-11 11:36:00','DATA',1727,NULL),
(88,4,'2026-11-17 00:17:00','DATA',182,2722.4),
(89,4,'2026-11-09 14:23:00','DATA',743,4690.7),
(90,4,'2026-12-11 16:16:00','VOICE',343,NULL),
(91,4,'2026-12-09 22:38:00','VOICE',NULL,NULL),
(92,4,'2026-12-12 10:59:00','VOICE',NULL,NULL),
(93,4,'2026-12-02 02:45:00','DATA',215,5288.6),
(94,4,'2026-12-13 07:31:00','DATA',1572,NULL),
(95,4,'2026-12-14 02:58:00','DATA',955,4409.6),
(96,5,'2026-10-16 16:30:00','VOICE',NULL,NULL),
(97,5,'2026-10-27 16:55:00','VOICE',205,NULL),
(98,5,'2026-10-29 09:01:00','VOICE',54,NULL),
(99,5,'2026-10-10 11:37:00','VOICE',645,NULL),
(100,5,'2026-10-11 09:01:00','DATA',554,962.2),
(101,5,'2026-10-17 09:43:00','DATA',1492,973.7),
(102,5,'2026-10-30 07:12:00','DATA',1182,583.3),
(103,5,'2026-10-03 21:32:00','DATA',370,485.1),
(104,5,'2026-10-19 00:03:00','DATA',1598,526.3),
(105,5,'2026-11-01 19:37:00','VOICE',469,NULL),
(106,5,'2026-11-20 18:34:00','VOICE',392,NULL),
(107,5,'2026-11-02 17:30:00','VOICE',342,NULL),
(108,5,'2026-11-05 13:49:00','VOICE',NULL,NULL),
(109,5,'2026-11-09 22:37:00','VOICE',276,NULL),
(110,5,'2026-11-01 04:08:00','DATA',221,769.0),
(111,5,'2026-11-03 11:37:00','DATA',1005,719.4),
(112,5,'2026-11-05 20:37:00','DATA',415,756.7),
(113,5,'2026-11-24 19:19:00','DATA',1385,802.4),
(114,5,'2026-11-30 10:32:00','DATA',1493,942.4),
(115,5,'2026-12-07 12:55:00','VOICE',172,NULL),
(116,5,'2026-12-13 22:46:00','VOICE',405,NULL),
(117,5,'2026-12-03 19:17:00','VOICE',831,NULL),
(118,5,'2026-12-02 00:24:00','DATA',701,1130.8),
(119,5,'2026-12-07 17:50:00','DATA',1734,941.6),
(120,6,'2026-10-15 16:14:00','VOICE',838,NULL),
(121,6,'2026-10-02 12:18:00','VOICE',383,NULL),
(122,6,'2026-10-01 17:53:00','VOICE',414,NULL),
(123,6,'2026-10-23 15:07:00','DATA',1023,1703.5),
(124,6,'2026-10-13 07:19:00','DATA',822,2025.6),
(125,6,'2026-10-26 02:33:00','DATA',1532,NULL),
(126,6,'2026-10-22 19:42:00','DATA',388,1852.2),
(127,6,'2026-11-19 14:18:00','VOICE',NULL,NULL),
(128,6,'2026-11-22 10:12:00','VOICE',NULL,NULL),
(129,6,'2026-11-24 08:22:00','VOICE',487,NULL),
(130,6,'2026-11-18 08:26:00','VOICE',670,NULL),
(131,6,'2026-11-16 17:48:00','VOICE',301,NULL),
(132,6,'2026-11-10 21:44:00','VOICE',167,NULL),
(133,6,'2026-11-18 04:43:00','DATA',1308,1827.9),
(134,6,'2026-11-06 15:34:00','DATA',242,2184.7),
(135,6,'2026-11-04 03:08:00','DATA',594,1485.6),
(136,6,'2026-11-16 11:51:00','DATA',1717,2040.9),
(137,6,'2026-12-08 11:23:00','VOICE',NULL,NULL),
(138,6,'2026-12-06 21:03:00','VOICE',625,NULL),
(139,6,'2026-12-15 12:49:00','VOICE',171,NULL),
(140,6,'2026-12-07 21:25:00','DATA',788,1644.6),
(141,6,'2026-12-09 01:19:00','DATA',352,2371.9),
(142,6,'2026-12-15 07:12:00','DATA',1041,NULL),
(143,7,'2026-10-07 11:32:00','VOICE',630,NULL),
(144,7,'2026-10-08 09:45:00','VOICE',492,NULL),
(145,7,'2026-10-27 22:25:00','VOICE',385,NULL),
(146,7,'2026-10-21 10:05:00','VOICE',652,NULL),
(147,7,'2026-10-05 17:36:00','VOICE',NULL,NULL),
(148,7,'2026-10-20 19:10:00','VOICE',178,NULL),
(149,7,'2026-10-09 00:50:00','DATA',1437,NULL),
(150,7,'2026-10-14 08:58:00','DATA',716,210.1),
(151,7,'2026-10-15 23:21:00','DATA',1056,204.3),
(152,7,'2026-10-03 13:34:00','DATA',907,214.5),
(153,7,'2026-11-07 21:19:00','VOICE',621,NULL),
(154,7,'2026-11-11 15:31:00','VOICE',476,NULL),
(155,7,'2026-11-07 19:22:00','VOICE',773,NULL),
(156,7,'2026-11-17 09:29:00','VOICE',35,NULL),
(157,7,'2026-11-19 19:42:00','VOICE',698,NULL),
(158,7,'2026-11-11 20:49:00','DATA',714,139.0),
(159,7,'2026-11-13 05:25:00','DATA',1110,212.4),
(160,7,'2026-11-07 06:54:00','DATA',632,186.3),
(161,7,'2026-11-08 12:54:00','DATA',209,217.0),
(162,7,'2026-12-07 16:28:00','VOICE',59,NULL),
(163,7,'2026-12-15 15:20:00','VOICE',NULL,NULL),
(164,7,'2026-12-15 19:39:00','DATA',437,NULL),
(165,7,'2026-12-17 12:36:00','DATA',240,131.9),
(166,7,'2026-12-04 20:28:00','DATA',1626,271.5),
(167,7,'2026-12-03 23:51:00','DATA',1659,235.1),
(168,8,'2026-10-20 19:54:00','VOICE',748,NULL),
(169,8,'2026-10-12 09:44:00','VOICE',762,NULL),
(170,8,'2026-10-28 15:03:00','VOICE',508,NULL),
(171,8,'2026-10-29 19:44:00','VOICE',188,NULL),
(172,8,'2026-10-22 08:51:00','VOICE',700,NULL),
(173,8,'2026-10-25 04:36:00','DATA',661,1093.8),
(174,8,'2026-10-12 19:41:00','DATA',1453,1814.3),
(175,8,'2026-10-25 17:06:00','DATA',159,NULL),
(176,8,'2026-10-05 17:38:00','DATA',951,1808.8),
(177,8,'2026-10-17 06:05:00','DATA',541,1999.6),
(178,8,'2026-11-17 07:18:00','VOICE',443,NULL),
(179,8,'2026-11-29 09:57:00','VOICE',174,NULL),
(180,8,'2026-11-08 11:17:00','VOICE',687,NULL),
(181,8,'2026-11-25 11:42:00','DATA',534,NULL),
(182,8,'2026-11-11 11:56:00','DATA',1127,1179.1),
(183,8,'2026-11-10 17:40:00','DATA',885,2252.5),
(184,8,'2026-12-10 16:44:00','VOICE',NULL,NULL),
(185,8,'2026-12-02 11:10:00','VOICE',804,NULL),
(186,8,'2026-12-13 22:54:00','VOICE',155,NULL),
(187,8,'2026-12-09 19:16:00','VOICE',506,NULL),
(188,8,'2026-12-15 22:08:00','DATA',919,1602.6),
(189,8,'2026-12-16 07:51:00','DATA',1348,NULL),
(190,8,'2026-12-14 04:00:00','DATA',1222,1784.8),
(191,8,'2026-12-18 18:59:00','DATA',450,1514.9),
(192,9,'2026-10-23 12:47:00','VOICE',851,NULL),
(193,9,'2026-10-07 19:22:00','VOICE',50,NULL),
(194,9,'2026-10-01 11:24:00','VOICE',679,NULL),
(195,9,'2026-10-15 18:36:00','VOICE',249,NULL),
(196,9,'2026-10-13 07:31:00','VOICE',155,NULL),
(197,9,'2026-10-15 17:10:00','VOICE',304,NULL),
(198,9,'2026-10-24 15:58:00','DATA',350,192.7),
(199,9,'2026-10-16 06:59:00','DATA',1067,241.7),
(200,9,'2026-10-29 12:48:00','DATA',1443,203.9),
(201,9,'2026-11-30 14:40:00','VOICE',480,NULL),
(202,9,'2026-11-21 22:43:00','VOICE',611,NULL),
(203,9,'2026-11-23 14:33:00','VOICE',793,NULL),
(204,9,'2026-11-20 15:05:00','VOICE',615,NULL),
(205,9,'2026-11-27 14:33:00','VOICE',621,NULL),
(206,9,'2026-11-30 07:35:00','VOICE',313,NULL),
(207,9,'2026-11-25 09:28:00','DATA',1444,200.8),
(208,9,'2026-11-06 06:42:00','DATA',1136,198.2),
(209,9,'2026-11-06 05:20:00','DATA',294,218.7),
(210,9,'2026-11-05 12:20:00','DATA',861,169.9),
(211,9,'2026-11-04 18:54:00','DATA',1666,NULL),
(212,9,'2026-12-19 20:35:00','VOICE',800,NULL),
(213,9,'2026-12-06 11:59:00','VOICE',580,NULL),
(214,9,'2026-12-16 12:50:00','DATA',1208,237.8),
(215,9,'2026-12-10 19:41:00','DATA',543,337.5),
(216,9,'2026-12-07 08:32:00','DATA',704,265.8),
(217,10,'2026-10-13 13:45:00','VOICE',796,NULL),
(218,10,'2026-10-19 08:36:00','VOICE',116,NULL),
(219,10,'2026-10-13 17:04:00','VOICE',397,NULL),
(220,10,'2026-10-30 17:50:00','VOICE',72,NULL),
(221,10,'2026-10-12 22:44:00','DATA',579,816.7),
(222,10,'2026-10-05 20:29:00','DATA',578,653.7),
(223,10,'2026-10-19 11:22:00','DATA',1365,852.8),
(224,10,'2026-10-16 04:13:00','DATA',1608,423.5),
(225,10,'2026-11-10 21:12:00','VOICE',NULL,NULL),
(226,10,'2026-11-27 17:01:00','VOICE',275,NULL),
(227,10,'2026-11-05 12:43:00','VOICE',504,NULL),
(228,10,'2026-11-09 15:43:00','VOICE',434,NULL),
(229,10,'2026-11-14 18:04:00','VOICE',403,NULL),
(230,10,'2026-11-28 11:53:00','DATA',352,827.4),
(231,10,'2026-11-05 10:09:00','DATA',1378,NULL),
(232,10,'2026-11-29 18:28:00','DATA',1759,429.5),
(240,11,'2026-10-27 15:15:00','VOICE',NULL,NULL),
(241,11,'2026-10-28 08:57:00','VOICE',NULL,NULL),
(242,11,'2026-10-19 12:16:00','VOICE',464,NULL),
(243,11,'2026-10-19 01:48:00','DATA',1546,535.9),
(244,11,'2026-10-25 22:41:00','DATA',1756,642.7),
(245,11,'2026-10-26 05:00:00','DATA',1618,767.9),
(246,11,'2026-10-27 17:59:00','DATA',582,473.8),
(247,11,'2026-10-06 01:39:00','DATA',709,510.6),
(248,11,'2026-11-26 11:12:00','VOICE',644,NULL),
(249,11,'2026-11-22 20:52:00','VOICE',51,NULL),
(250,11,'2026-11-21 13:10:00','VOICE',NULL,NULL),
(251,11,'2026-11-17 22:36:00','DATA',1646,626.4),
(252,11,'2026-11-02 01:03:00','DATA',1778,380.7),
(253,11,'2026-11-05 08:04:00','DATA',898,541.7),
(254,11,'2026-11-19 17:49:00','DATA',688,495.2),
(255,11,'2026-11-10 20:29:00','DATA',127,699.0),
(256,11,'2026-12-19 07:20:00','VOICE',75,NULL),
(257,11,'2026-12-11 18:04:00','VOICE',669,NULL),
(258,11,'2026-12-07 20:28:00','DATA',392,713.0),
(259,11,'2026-12-02 20:48:00','DATA',1798,972.0),
(260,12,'2026-10-29 14:42:00','VOICE',407,NULL),
(261,12,'2026-10-13 22:16:00','VOICE',546,NULL),
(262,12,'2026-10-17 12:32:00','VOICE',169,NULL),
(263,12,'2026-10-15 14:22:00','VOICE',482,NULL),
(264,12,'2026-10-08 16:49:00','VOICE',NULL,NULL),
(265,12,'2026-10-05 11:38:00','VOICE',811,NULL),
(266,12,'2026-10-20 14:57:00','DATA',151,61.6),
(267,12,'2026-10-15 04:37:00','DATA',639,60.8),
(268,12,'2026-10-29 12:07:00','DATA',481,103.2),
(269,12,'2026-11-11 18:24:00','VOICE',308,NULL),
(270,12,'2026-11-16 17:22:00','VOICE',343,NULL),
(271,12,'2026-11-07 14:18:00','VOICE',614,NULL),
(272,12,'2026-11-04 10:02:00','VOICE',494,NULL),
(273,12,'2026-11-25 03:42:00','DATA',1521,104.7),
(274,12,'2026-11-15 16:34:00','DATA',332,74.0),
(275,12,'2026-11-10 03:33:00','DATA',1703,118.6),
(276,12,'2026-12-05 15:03:00','VOICE',298,NULL),
(277,12,'2026-12-10 14:02:00','VOICE',546,NULL),
(278,12,'2026-12-07 22:27:00','VOICE',318,NULL),
(279,12,'2026-12-17 20:20:00','VOICE',78,NULL),
(280,12,'2026-12-18 17:43:00','DATA',567,129.2),
(281,12,'2026-12-15 05:06:00','DATA',1730,NULL),
(282,13,'2026-10-23 22:11:00','VOICE',NULL,NULL),
(283,13,'2026-10-27 15:54:00','VOICE',503,NULL),
(284,13,'2026-10-18 07:32:00','VOICE',285,NULL),
(285,13,'2026-10-14 20:36:00','VOICE',752,NULL),
(286,13,'2026-10-18 17:13:00','VOICE',193,NULL),
(287,13,'2026-10-08 21:41:00','DATA',277,4814.3),
(288,13,'2026-10-08 11:55:00','DATA',907,4829.2),
(289,13,'2026-10-07 13:28:00','DATA',1285,3870.4),
(290,13,'2026-10-22 04:52:00','DATA',420,3801.2),
(291,13,'2026-11-03 10:14:00','VOICE',398,NULL),
(292,13,'2026-11-16 14:47:00','VOICE',380,NULL),
(293,13,'2026-11-27 15:30:00','VOICE',808,NULL),
(294,13,'2026-11-18 11:04:00','VOICE',180,NULL),
(295,13,'2026-11-07 12:28:00','VOICE',216,NULL),
(296,13,'2026-11-19 10:02:00','VOICE',864,NULL),
(297,13,'2026-11-24 23:18:00','DATA',833,3276.0),
(298,13,'2026-11-28 04:37:00','DATA',1209,4201.6),
(299,13,'2026-11-27 15:31:00','DATA',494,3588.8),
(300,13,'2026-11-10 07:49:00','DATA',1500,NULL),
(301,13,'2026-11-22 16:53:00','DATA',1544,2422.6),
(308,14,'2026-10-06 09:29:00','VOICE',284,NULL),
(309,14,'2026-10-10 22:46:00','VOICE',714,NULL),
(310,14,'2026-10-13 13:23:00','VOICE',578,NULL),
(311,14,'2026-10-14 17:35:00','VOICE',736,NULL),
(312,14,'2026-10-07 05:56:00','DATA',350,544.5),
(313,14,'2026-10-20 11:54:00','DATA',891,463.1),
(314,14,'2026-10-09 23:54:00','DATA',1380,717.3),
(315,14,'2026-10-29 13:10:00','DATA',803,666.0),
(316,14,'2026-10-17 16:32:00','DATA',1439,417.6),
(317,14,'2026-11-21 20:55:00','VOICE',862,NULL),
(318,14,'2026-11-08 12:13:00','VOICE',736,NULL),
(319,14,'2026-11-15 09:21:00','VOICE',786,NULL),
(320,14,'2026-11-04 07:32:00','DATA',679,646.9),
(321,14,'2026-11-18 21:53:00','DATA',1355,522.2),
(322,14,'2026-11-17 02:16:00','DATA',1579,798.4),
(323,14,'2026-11-25 23:58:00','DATA',1540,571.7),
(324,14,'2026-11-15 11:14:00','DATA',883,587.7),
(325,14,'2026-12-08 10:19:00','VOICE',445,NULL),
(326,14,'2026-12-14 17:31:00','VOICE',265,NULL),
(327,14,'2026-12-14 11:06:00','VOICE',654,NULL),
(328,14,'2026-12-01 08:43:00','VOICE',706,NULL),
(329,14,'2026-12-18 13:36:00','DATA',738,951.2),
(330,14,'2026-12-07 21:28:00','DATA',900,903.1),
(331,15,'2026-10-04 09:03:00','VOICE',73,NULL),
(332,15,'2026-10-10 15:22:00','VOICE',340,NULL),
(333,15,'2026-10-26 18:12:00','VOICE',661,NULL),
(334,15,'2026-10-08 08:36:00','VOICE',207,NULL),
(335,15,'2026-10-17 13:54:00','VOICE',766,NULL),
(336,15,'2026-10-30 17:21:00','VOICE',576,NULL),
(337,15,'2026-10-08 00:32:00','DATA',1740,1307.7),
(338,15,'2026-10-24 22:31:00','DATA',1154,NULL),
(339,15,'2026-10-05 12:34:00','DATA',443,1374.7),
(340,15,'2026-10-05 15:54:00','DATA',1345,1529.5),
(341,15,'2026-10-06 07:43:00','DATA',795,912.1),
(342,15,'2026-11-23 13:00:00','VOICE',797,NULL),
(343,15,'2026-11-19 15:55:00','VOICE',768,NULL),
(344,15,'2026-11-14 11:02:00','VOICE',844,NULL),
(345,15,'2026-11-17 09:36:00','VOICE',155,NULL),
(346,15,'2026-11-24 20:19:00','VOICE',813,NULL),
(347,15,'2026-11-08 08:42:00','VOICE',773,NULL),
(348,15,'2026-11-02 00:35:00','DATA',809,898.0),
(349,15,'2026-11-01 03:51:00','DATA',1710,1237.3),
(350,15,'2026-11-23 02:06:00','DATA',995,1166.4),
(351,15,'2026-11-18 08:54:00','DATA',932,1095.3),
(352,15,'2026-12-04 10:35:00','VOICE',705,NULL),
(353,15,'2026-12-15 22:47:00','VOICE',374,NULL),
(354,15,'2026-12-16 08:49:00','VOICE',648,NULL),
(355,15,'2026-12-19 23:36:00','DATA',950,NULL),
(356,15,'2026-12-14 16:32:00','DATA',589,1444.5),
(357,18,'2026-10-09 12:16:00','VOICE',812,NULL),
(358,18,'2026-10-29 17:03:00','VOICE',885,NULL),
(359,18,'2026-10-23 15:30:00','VOICE',104,NULL),
(360,18,'2026-10-23 15:17:00','VOICE',715,NULL),
(361,18,'2026-10-29 16:26:00','VOICE',286,NULL),
(362,18,'2026-10-06 17:39:00','VOICE',570,NULL),
(363,18,'2026-10-17 12:18:00','DATA',1317,293.1),
(364,18,'2026-10-26 16:31:00','DATA',1779,446.5),
(365,18,'2026-10-02 18:55:00','DATA',1726,266.5),
(366,18,'2026-10-08 10:36:00','DATA',1695,225.1),
(367,18,'2026-11-28 22:11:00','VOICE',125,NULL),
(368,18,'2026-11-06 14:21:00','VOICE',405,NULL),
(369,18,'2026-11-23 14:24:00','VOICE',233,NULL),
(370,18,'2026-11-11 08:47:00','VOICE',669,NULL),
(371,18,'2026-11-19 16:40:00','VOICE',284,NULL),
(372,18,'2026-11-21 07:31:00','VOICE',116,NULL),
(373,18,'2026-11-18 13:32:00','DATA',909,NULL),
(374,18,'2026-11-26 19:00:00','DATA',964,236.1),
(375,18,'2026-11-06 12:13:00','DATA',547,261.8),
(376,18,'2026-11-05 02:14:00','DATA',600,312.6),
(377,18,'2026-12-13 10:44:00','VOICE',83,NULL),
(378,18,'2026-12-15 16:06:00','VOICE',389,NULL),
(379,18,'2026-12-11 14:59:00','VOICE',NULL,NULL),
(380,18,'2026-12-01 07:38:00','VOICE',NULL,NULL),
(381,18,'2026-12-01 08:33:00','DATA',1294,303.0),
(382,18,'2026-12-04 09:10:00','DATA',1458,415.7),
(383,18,'2026-12-03 23:48:00','DATA',1751,471.7),
(384,18,'2026-12-02 07:47:00','DATA',1279,264.4);

INSERT INTO invoices VALUES
(1,1,'inv_202609_1','2026-09-01','2026-09-21',146.32,'2026-09-21'),
(2,1,'inv_202610_2','2026-10-01','2026-10-21',175.82,'2026-10-30'),
(3,1,'inv_202611_3','2026-11-01','2026-11-21',258.42,'2026-11-17'),
(4,1,' INV_202612_4 ','2026-12-01','2026-12-21',175.82,'2026-12-10'),
(5,2,'inv_202609_5','2026-09-01','2026-09-21',234.82,'2026-09-21'),
(6,2,'inv_202610_6','2026-10-01','2026-10-21',293.82,'2026-10-18'),
(7,2,'inv_202611_7','2026-11-01','2026-11-21',234.82,'2026-11-21'),
(8,2,' INV_202612_8 ','2026-12-01','2026-12-21',234.82,NULL),
(9,3,'inv_202609_9','2026-09-01','2026-09-21',470.82,'2026-09-21'),
(10,3,'inv_202610_10','2026-10-01','2026-10-21',470.82,NULL),
(11,3,'inv_202611_11','2026-11-01','2026-11-21',470.82,NULL),
(12,3,' INV_202612_12 ','2026-12-01','2026-12-21',529.82,NULL),
(13,4,'inv_202609_13','2026-09-01','2026-09-21',765.82,'2026-09-16'),
(14,4,'inv_202610_14','2026-10-01','2026-10-21',706.82,'2026-10-20'),
(15,4,'inv_202611_15','2026-11-01','2026-11-21',706.82,'2026-11-21'),
(16,4,' INV_202612_16 ','2026-12-01','2026-12-21',706.82,NULL),
(17,5,'inv_202609_17','2026-09-01','2026-09-21',376.42,'2026-09-16'),
(18,5,'inv_202610_18','2026-10-01','2026-10-21',234.82,'2026-10-30'),
(19,5,'inv_202611_19','2026-11-01','2026-11-21',293.82,NULL),
(20,5,' INV_202612_20 ','2026-12-01','2026-12-21',234.82,NULL),
(21,6,'inv_202609_21','2026-09-01','2026-09-21',529.82,'2026-09-20'),
(22,6,'inv_202610_22','2026-10-01','2026-10-21',612.42,'2026-10-21'),
(23,6,'inv_202611_23','2026-11-01','2026-11-21',470.82,'2026-11-21'),
(24,6,' INV_202612_24 ','2026-12-01','2026-12-21',612.42,NULL),
(25,7,'inv_202609_25','2026-09-01','2026-09-21',175.82,'2026-09-17'),
(26,7,'inv_202610_26','2026-10-01','2026-10-21',116.82,'2026-10-25'),
(27,7,'inv_202611_27','2026-11-01','2026-11-21',146.32,'2026-11-21'),
(28,7,' INV_202612_28 ','2026-12-01','2026-12-21',116.82,NULL),
(29,8,'inv_202609_29','2026-09-01','2026-09-21',264.32,'2026-09-19'),
(30,8,'inv_202610_30','2026-10-01','2026-10-21',234.82,NULL),
(31,8,'inv_202611_31','2026-11-01','2026-11-21',234.82,NULL),
(32,8,' INV_202612_32 ','2026-12-01','2026-12-21',264.32,NULL),
(33,9,'inv_202609_33','2026-09-01','2026-09-21',199.42,'2026-09-17'),
(34,9,'inv_202610_34','2026-10-01','2026-10-21',57.82,'2026-10-25'),
(35,9,'inv_202611_35','2026-11-01','2026-11-21',57.82,'2026-12-03'),
(36,9,' INV_202612_36 ','2026-12-01','2026-12-21',116.82,NULL),
(37,10,'inv_202609_37','2026-09-01','2026-09-21',500.32,'2026-09-21'),
(38,10,'inv_202610_38','2026-10-01','2026-10-21',612.42,'2026-10-20'),
(39,10,'inv_202611_39','2026-11-01','2026-11-21',470.82,'2026-11-17'),
(40,10,' INV_202612_40 ','2026-12-01','2026-12-21',500.32,NULL),
(41,11,'inv_202609_41','2026-09-01','2026-09-21',264.32,'2026-09-21'),
(42,11,'inv_202610_42','2026-10-01','2026-10-21',234.82,'2026-10-20'),
(43,11,'inv_202611_43','2026-11-01','2026-11-21',234.82,'2026-11-21'),
(44,11,' INV_202612_44 ','2026-12-01','2026-12-21',234.82,NULL),
(45,12,'inv_202609_45','2026-09-01','2026-09-21',116.82,'2026-09-21'),
(46,12,'inv_202610_46','2026-10-01','2026-10-21',258.42,NULL),
(47,12,'inv_202611_47','2026-11-01','2026-11-21',116.82,'2026-11-21'),
(48,12,' INV_202612_48 ','2026-12-01','2026-12-21',116.82,NULL),
(49,13,'inv_202609_49','2026-09-01','2026-09-21',706.82,'2026-09-18'),
(50,13,'inv_202610_50','2026-10-01','2026-10-21',848.42,'2026-10-25'),
(51,13,'inv_202611_51','2026-11-01','2026-11-21',848.42,'2026-11-17'),
(52,13,' INV_202612_52 ','2026-12-01','2026-12-21',706.82,NULL),
(53,14,'inv_202609_53','2026-09-01','2026-09-21',234.82,'2026-09-19'),
(54,14,'inv_202610_54','2026-10-01','2026-10-21',376.42,'2026-10-30'),
(55,14,'inv_202611_55','2026-11-01','2026-11-21',234.82,NULL),
(56,14,' INV_202612_56 ','2026-12-01','2026-12-21',234.82,NULL),
(57,15,'inv_202609_57','2026-09-01','2026-09-21',470.82,'2026-09-20'),
(58,15,'inv_202610_58','2026-10-01','2026-10-21',612.42,'2026-10-20'),
(59,15,'inv_202611_59','2026-11-01','2026-11-21',612.42,'2026-11-21'),
(60,15,' INV_202612_60 ','2026-12-01','2026-12-21',529.82,NULL),
(61,16,'inv_202609_61','2026-09-01','2026-09-21',116.82,'2026-09-20'),
(62,16,'inv_202610_62','2026-10-01','2026-10-21',57.82,'2026-10-20'),
(63,16,'inv_202611_63','2026-11-01','2026-11-21',57.82,'2026-11-21'),
(64,16,' INV_202612_64 ','2026-12-01','2026-12-21',87.32,NULL),
(65,18,'inv_202609_65','2026-09-01','2026-09-21',234.82,'2026-09-19'),
(66,18,'inv_202610_66','2026-10-01','2026-10-21',234.82,'2026-10-18'),
(67,18,'inv_202611_67','2026-11-01','2026-11-21',264.32,NULL),
(68,18,' INV_202612_68 ','2026-12-01','2026-12-21',234.82,NULL);

/* ---------------------------------------------------------------------
   1. REPORT PARAMETERS  -- fixed so that results are reproducible.
      For live use replace @as_of with CURDATE().
   --------------------------------------------------------------------- */
SET @as_of        = '2026-12-20';                 -- "today" for the report
SET @period_start = '2026-12-01';                 -- usage period: month-to-date
SET @period_end   = @as_of + INTERVAL 1 DAY;      -- exclusive upper bound
SET @bill_month   = '2026-11-01';                 -- billing month used for ARPU

/* =====================================================================
   Q1. TOTAL CALL MINUTES PER PLAN
   PURPOSE : Show how much voice traffic each plan generates in the period.
   EXPECTED: One row per plan (6 rows, including plans with 0 subscribers).
             Columns: plan_id, plan_name, subscribers, voice_calls,
             total_call_minutes.  'Student 149' shows 0 / 0 / 0.0 because
             of the LEFT JOINs + COALESCE.  Sorted by minutes, highest first.
   NOTE    : date filters live in the ON clause; putting them in WHERE would
             turn the LEFT JOIN into an inner join and drop empty plans.
   ===================================================================== */
SELECT p.plan_id,
       p.plan_name,
       COUNT(DISTINCT s.subscriber_id)                    AS subscribers,
       COUNT(c.call_id)                                   AS voice_calls,
       ROUND(COALESCE(SUM(c.duration_sec), 0) / 60, 1)    AS total_call_minutes
FROM plans p
LEFT JOIN subscribers s   ON s.plan_id = p.plan_id
LEFT JOIN call_records c  ON c.subscriber_id = s.subscriber_id
                         AND c.call_type = 'VOICE'
                         AND c.call_start >= @period_start
                         AND c.call_start <  @period_end
GROUP BY p.plan_id, p.plan_name
ORDER BY total_call_minutes DESC, p.plan_id;

/* =====================================================================
   Q2. SUBSCRIBERS EXCEEDING THEIR DATA LIMIT
   PURPOSE : Identify fair-use breaches / upsell candidates.
   EXPECTED: Only subscribers whose month-to-date data (MB) is greater than
             their plan's data_limit_mb.  Columns: subscriber_id, msisdn,
             name, plan_name, data_limit_mb, used_mb, excess_mb, pct_of_limit.
             Sorted by excess_mb descending.  pct_of_limit > 100 for all rows.
   ===================================================================== */
SELECT s.subscriber_id,
       s.msisdn,
       s.name,
       p.plan_name,
       p.data_limit_mb,
       ROUND(SUM(c.data_used_mb), 1)                              AS used_mb,
       ROUND(SUM(c.data_used_mb) - p.data_limit_mb, 1)            AS excess_mb,
       ROUND(100 * SUM(c.data_used_mb) / p.data_limit_mb, 1)      AS pct_of_limit
FROM subscribers s
JOIN plans p         ON p.plan_id = s.plan_id
JOIN call_records c  ON c.subscriber_id = s.subscriber_id
                    AND c.call_type = 'DATA'
                    AND c.call_start >= @period_start
                    AND c.call_start <  @period_end
GROUP BY s.subscriber_id, s.msisdn, s.name, p.plan_name, p.data_limit_mb
HAVING SUM(c.data_used_mb) > p.data_limit_mb      -- HAVING: filter on the aggregate
ORDER BY excess_mb DESC;

/* =====================================================================
   Q3. MONTH-WISE REVENUE
   PURPOSE : Billed vs collected revenue trend with month-over-month change.
   EXPECTED: One row per billing month (Sep-Dec 2026 = 4 rows).  Columns:
             bill_month, invoices, billed, collected, outstanding,
             collection_pct, billed_mom_pct (NULL for the first month).
             billed = collected + outstanding on every row.
   ===================================================================== */
WITH monthly AS (
  SELECT DATE_FORMAT(invoice_date, '%Y-%m')                                  AS bill_month,
         COUNT(*)                                                            AS invoices,
         SUM(amount)                                                         AS billed,
         SUM(CASE WHEN paid_date IS NOT NULL THEN amount ELSE 0 END)         AS collected,
         SUM(CASE WHEN paid_date IS NULL     THEN amount ELSE 0 END)         AS outstanding
  FROM invoices
  GROUP BY DATE_FORMAT(invoice_date, '%Y-%m')
)
SELECT bill_month,
       invoices,
       billed,
       collected,
       outstanding,
       ROUND(100 * collected / billed, 1)                                    AS collection_pct,
       ROUND(100 * (billed - LAG(billed) OVER (ORDER BY bill_month))
                 / LAG(billed) OVER (ORDER BY bill_month), 1)                AS billed_mom_pct
FROM monthly
ORDER BY bill_month;

/* =====================================================================
   Q4. INVOICES OVERDUE BY MORE THAN 15 DAYS
   PURPOSE : Collections worklist - unpaid invoices more than 15 days past due.
   EXPECTED: Unpaid invoices only (paid_date IS NULL) with
             DATEDIFF(@as_of, due_date) > 15.  Columns: formatted invoice
             number, subscriber, msisdn, due_date, amount, days_overdue.
             Oldest / most overdue first.  December invoices do not appear
             (they are not yet due).
   ===================================================================== */
SELECT CONCAT('INV-', SUBSTRING_INDEX(SUBSTRING_INDEX(UPPER(TRIM(i.invoice_no)), '_', 2), '_', -1),
              '-',    LPAD(SUBSTRING_INDEX(UPPER(TRIM(i.invoice_no)), '_', -1), 6, '0'))  AS invoice_number,
       s.name,
       s.msisdn,
       i.due_date,
       i.amount,
       DATEDIFF(@as_of, i.due_date)                                                       AS days_overdue
FROM invoices i
JOIN subscribers s ON s.subscriber_id = i.subscriber_id
WHERE i.paid_date IS NULL
  AND DATEDIFF(@as_of, i.due_date) > 15
ORDER BY days_overdue DESC, i.invoice_id;

/* =====================================================================
   Q5. SUBSCRIBERS WITH NO USAGE
   PURPOSE : Find active lines with zero usage in the period (churn risk).
   EXPECTED: ACTIVE subscribers having no call_records row in the period.
             Columns: subscriber_id, msisdn, name, circle, plan_name,
             last_usage (NULL = never used), days_since_last_use.
             Uses NOT EXISTS, which is NULL-safe (NOT IN would return nothing
             if the subquery ever contained a NULL).
   ===================================================================== */
SELECT s.subscriber_id,
       s.msisdn,
       s.name,
       s.circle,
       p.plan_name,
       (SELECT MAX(c2.call_start) FROM call_records c2
         WHERE c2.subscriber_id = s.subscriber_id)                         AS last_usage,
       DATEDIFF(@as_of, (SELECT MAX(c3.call_start) FROM call_records c3
                          WHERE c3.subscriber_id = s.subscriber_id))       AS days_since_last_use
FROM subscribers s
JOIN plans p ON p.plan_id = s.plan_id
WHERE s.status = 'ACTIVE'
  AND NOT EXISTS (SELECT 1
                    FROM call_records c
                   WHERE c.subscriber_id = s.subscriber_id
                     AND c.call_start >= @period_start
                     AND c.call_start <  @period_end)
ORDER BY s.subscriber_id;

/* =====================================================================
   Q6. AVERAGE REVENUE PER USER (ARPU) BY CIRCLE
   PURPOSE : Compare revenue yield of each circle for one billing month.
   EXPECTED: One row per circle (4 rows).  Columns: circle, active_subscribers,
             invoiced_revenue, arpu (= revenue / ACTIVE subscribers, rounded
             to 2 dp).  The denominator counts every active subscriber, even
             those with no invoice that month, so ARPU is not inflated.
   ===================================================================== */
SELECT s.circle,
       COUNT(DISTINCT s.subscriber_id)                                       AS active_subscribers,
       ROUND(COALESCE(SUM(i.amount), 0), 2)                                  AS invoiced_revenue,
       ROUND(COALESCE(SUM(i.amount), 0) / COUNT(DISTINCT s.subscriber_id), 2) AS arpu
FROM subscribers s
LEFT JOIN invoices i ON i.subscriber_id = s.subscriber_id
                    AND i.invoice_date >= @bill_month
                    AND i.invoice_date <  @bill_month + INTERVAL 1 MONTH
WHERE s.status = 'ACTIVE'
GROUP BY s.circle
ORDER BY arpu DESC;

/* =====================================================================
   Q7. PLAN POPULARITY
   PURPOSE : Rank plans by subscriber base and market share.
   EXPECTED: One row per plan (6 rows).  Columns: plan_name, monthly_fee,
             subscribers, share_pct (sums to 100), popularity_rank
             (RANK(): ties share a rank, e.g. two plans on rank 4).
             The unused 'Student 149' plan appears with 0 and the lowest rank.
   ===================================================================== */
SELECT p.plan_name,
       p.monthly_fee,
       COUNT(s.subscriber_id)                                                AS subscribers,
       ROUND(100 * COUNT(s.subscriber_id) / SUM(COUNT(s.subscriber_id)) OVER (), 1) AS share_pct,
       RANK() OVER (ORDER BY COUNT(s.subscriber_id) DESC)                    AS popularity_rank
FROM plans p
LEFT JOIN subscribers s ON s.plan_id = p.plan_id
GROUP BY p.plan_id, p.plan_name, p.monthly_fee
ORDER BY popularity_rank, p.plan_id;

/* =====================================================================
   Q8. TOP-10 DATA CONSUMERS
   PURPOSE : Identify the heaviest data users in the period (network planning,
             upsell targeting).
   EXPECTED: Exactly 10 rows ordered by total_data_mb descending.  Columns:
             rank_no, subscriber_id, name, circle, plan_name, total_data_mb,
             sessions.  NULL data_used_mb values are skipped by SUM.
   ===================================================================== */
SELECT RANK() OVER (ORDER BY SUM(c.data_used_mb) DESC) AS rank_no,
       s.subscriber_id,
       s.name,
       s.circle,
       p.plan_name,
       ROUND(SUM(c.data_used_mb), 1)                   AS total_data_mb,
       COUNT(*)                                        AS sessions
FROM call_records c
JOIN subscribers s ON s.subscriber_id = c.subscriber_id
JOIN plans p       ON p.plan_id = s.plan_id
WHERE c.call_type = 'DATA'
  AND c.call_start >= @period_start
  AND c.call_start <  @period_end
GROUP BY s.subscriber_id, s.name, s.circle, p.plan_name
ORDER BY total_data_mb DESC, s.subscriber_id
LIMIT 10;

/* =====================================================================
   3. STRING AND DATE FUNCTIONS  (Task 2)
   PURPOSE : Clean the raw invoice_no, build a presentation format and derive
             a due-date status for every invoice.
   FUNCTIONS: TRIM, UPPER, SUBSTRING_INDEX, LPAD, CONCAT, DATE_FORMAT,
             DATEDIFF, DATE_ADD, DAYNAME, CASE.
   EXPECTED: 68 rows (one per invoice).  raw_invoice_no shows the messy
             stored value (note leading/trailing blanks and lower case);
             invoice_number is always 'INV-YYYYMM-NNNNNN'.  due_status is one
             of PAID_ON_TIME, PAID_LATE_BY_nD, DUE_TODAY, DUE_IN_nD,
             OVERDUE_1-15D, OVERDUE_16-30D, OVERDUE_30D+.
   ===================================================================== */
SELECT i.invoice_id,
       CONCAT('[', i.invoice_no, ']')                                         AS raw_invoice_no,
       CONCAT('INV-',
              SUBSTRING_INDEX(SUBSTRING_INDEX(UPPER(TRIM(i.invoice_no)), '_', 2), '_', -1),
              '-',
              LPAD(SUBSTRING_INDEX(UPPER(TRIM(i.invoice_no)), '_', -1), 6, '0')) AS invoice_number,
       DATE_FORMAT(i.invoice_date, '%d %b %Y')                                AS invoice_date_fmt,
       DATE_FORMAT(i.due_date,     '%d %b %Y (%a)')                           AS due_date_fmt,
       DATEDIFF(i.due_date, i.invoice_date)                                   AS credit_days,
       (i.due_date = DATE_ADD(i.invoice_date, INTERVAL 20 DAY))               AS due_rule_ok,
       CASE
         WHEN i.paid_date IS NOT NULL AND i.paid_date <= i.due_date THEN 'PAID_ON_TIME'
         WHEN i.paid_date IS NOT NULL THEN CONCAT('PAID_LATE_BY_', DATEDIFF(i.paid_date, i.due_date), 'D')
         WHEN i.due_date =  @as_of THEN 'DUE_TODAY'
         WHEN i.due_date >  @as_of THEN CONCAT('DUE_IN_', DATEDIFF(i.due_date, @as_of), 'D')
         WHEN DATEDIFF(@as_of, i.due_date) <= 15 THEN 'OVERDUE_1-15D'
         WHEN DATEDIFF(@as_of, i.due_date) <= 30 THEN 'OVERDUE_16-30D'
         ELSE 'OVERDUE_30D+'
       END                                                                    AS due_status
FROM invoices i
ORDER BY i.invoice_id;

/* Summary of the statuses above (handy for the output document) */
SELECT CASE
         WHEN paid_date IS NOT NULL AND paid_date <= due_date THEN 'PAID_ON_TIME'
         WHEN paid_date IS NOT NULL THEN 'PAID_LATE'
         WHEN due_date >= @as_of THEN 'NOT_YET_OVERDUE'
         WHEN DATEDIFF(@as_of, due_date) <= 15 THEN 'OVERDUE_1-15D'
         WHEN DATEDIFF(@as_of, due_date) <= 30 THEN 'OVERDUE_16-30D'
         ELSE 'OVERDUE_30D+'
       END                       AS status_bucket,
       COUNT(*)                  AS invoices,
       ROUND(SUM(amount), 2)     AS amount
FROM invoices
GROUP BY status_bucket
ORDER BY invoices DESC;

/* =====================================================================
   4. EFFECT OF NULL ON SUM AND AVG  (Task 3)
   Rules demonstrated:
     R1  SUM / AVG / MIN / MAX silently IGNORE NULL values.
     R2  COUNT(col) ignores NULLs, COUNT(*) does not.
     R3  SUM and AVG of an EMPTY set (or all-NULL set) return NULL, not 0.
     R4  AVG(col) = SUM(col) / COUNT(col)  - the denominator excludes NULLs,
         so it differs from AVG(COALESCE(col,0)) and from SUM / COUNT(*).
     R5  An average of per-subscriber sums skips the NULL subscribers, which
         overstates the average when "no usage" really means 0.
   ===================================================================== */

/* 4A. Column level: Dec month-to-date DATA rows (R1, R2, R4) ------------
   EXPECTED: 1 row.  rows_total > rows_with_value (some usage not reported).
             avg_ignoring_null = sum_mb / rows_with_value is HIGHER than
             avg_nulls_as_zero = sum_mb / rows_total.                      */
SELECT COUNT(*)                                   AS rows_total,
       COUNT(data_used_mb)                        AS rows_with_value,
       COUNT(*) - COUNT(data_used_mb)             AS rows_null,
       ROUND(SUM(data_used_mb), 1)                AS sum_mb,
       ROUND(AVG(data_used_mb), 2)                AS avg_ignoring_null,
       ROUND(SUM(data_used_mb) / COUNT(*), 2)     AS sum_div_count_star,
       ROUND(AVG(COALESCE(data_used_mb, 0)), 2)   AS avg_nulls_as_zero
FROM call_records
WHERE call_type = 'DATA'
  AND call_start >= @period_start AND call_start < @period_end;

/* 4B. Subscriber level: LEFT JOIN so subscribers with missing usage rows
       are kept (R3).
   EXPECTED: 18 rows.  Subscribers 10, 13, 16 and 17 (no Dec rows) show
             NULL in sum_raw / avg_raw but 0 in sum_coalesced.  A subscriber
             whose only Dec data rows are NULL would behave the same.       */
SELECT s.subscriber_id,
       s.name,
       COUNT(c.call_id)                           AS usage_rows,
       COUNT(c.data_used_mb)                      AS rows_with_value,
       SUM(c.data_used_mb)                        AS sum_raw,         -- NULL when nothing to add
       COALESCE(SUM(c.data_used_mb), 0)           AS sum_coalesced,   -- 0 when nothing to add
       ROUND(AVG(c.data_used_mb), 1)              AS avg_raw,         -- NULLs excluded
       ROUND(AVG(COALESCE(c.data_used_mb, 0)), 1) AS avg_nulls_as_zero
FROM subscribers s
LEFT JOIN call_records c ON c.subscriber_id = s.subscriber_id
                        AND c.call_type = 'DATA'
                        AND c.call_start >= @period_start
                        AND c.call_start <  @period_end
GROUP BY s.subscriber_id, s.name
ORDER BY s.subscriber_id;

/* 4C. Average usage PER SUBSCRIBER - the pitfall (R5) ------------------
   EXPECTED: 1 row.  subscribers_counted_by_avg < total_subscribers.
             avg_skipping_nulls  > avg_treating_missing_as_zero.            */
WITH per_sub AS (
  SELECT s.subscriber_id, SUM(c.data_used_mb) AS total_mb
  FROM subscribers s
  LEFT JOIN call_records c ON c.subscriber_id = s.subscriber_id
                          AND c.call_type = 'DATA'
                          AND c.call_start >= @period_start
                          AND c.call_start <  @period_end
  GROUP BY s.subscriber_id
)
SELECT COUNT(*)                                  AS total_subscribers,
       COUNT(total_mb)                           AS subscribers_counted_by_avg,
       ROUND(SUM(total_mb), 1)                   AS sum_mb,
       ROUND(AVG(total_mb), 1)                   AS avg_skipping_nulls,
       ROUND(AVG(COALESCE(total_mb, 0)), 1)      AS avg_treating_missing_as_zero
FROM per_sub;
