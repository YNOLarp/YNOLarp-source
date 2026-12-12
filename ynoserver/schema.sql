/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19-11.8.6-MariaDB, for debian-linux-gnu (x86_64)
--
-- Host: localhost    Database: ynolarp
-- ------------------------------------------------------
-- Server version	11.8.6-MariaDB-5ubuntu0.1 from Ubuntu

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;

--
-- Table structure for table `2kkiApiQueries`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `2kkiApiQueries` (
  `action` varchar(64) NOT NULL,
  `query` varchar(512) NOT NULL,
  `response` longtext NOT NULL,
  `timestampExpired` datetime NOT NULL,
  PRIMARY KEY (`action`,`query`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `accounts`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `accounts` (
  `uuid` varchar(16) NOT NULL,
  `user` varchar(64) NOT NULL,
  `pass` varchar(255) NOT NULL,
  `ip` varchar(45) DEFAULT NULL,
  `badge` varchar(128) NOT NULL DEFAULT 'null',
  `inactive` tinyint(1) NOT NULL DEFAULT 0,
  `timestampLoggedIn` datetime DEFAULT NULL,
  `badgeSlotRows` int(11) NOT NULL DEFAULT 1,
  `badgeSlotCols` int(11) NOT NULL DEFAULT 3,
  `screenshotLimit` int(11) NOT NULL DEFAULT 10,
  PRIMARY KEY (`uuid`),
  UNIQUE KEY `user` (`user`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `badges`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `badges` (
  `badgeId` varchar(128) NOT NULL,
  `game` varchar(32) NOT NULL,
  `bp` int(11) NOT NULL DEFAULT 0,
  `hidden` tinyint(1) NOT NULL DEFAULT 0,
  `percentUnlocked` double NOT NULL DEFAULT 0,
  PRIMARY KEY (`badgeId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `chatMessages`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `chatMessages` (
  `msgId` varchar(64) NOT NULL,
  `game` varchar(32) NOT NULL,
  `uuid` varchar(16) NOT NULL,
  `mapId` varchar(16) NOT NULL,
  `prevMapId` varchar(16) NOT NULL DEFAULT '',
  `prevLocations` text NOT NULL,
  `x` int(11) NOT NULL DEFAULT 0,
  `y` int(11) NOT NULL DEFAULT 0,
  `contents` text NOT NULL,
  `timestamp` datetime(6) NOT NULL DEFAULT current_timestamp(6),
  `partyId` int(11) DEFAULT NULL,
  PRIMARY KEY (`msgId`),
  KEY `game` (`game`,`timestamp`),
  KEY `uuid` (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `eventCompletions`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `eventCompletions` (
  `eventId` int(11) NOT NULL,
  `uuid` varchar(16) NOT NULL,
  `type` int(11) NOT NULL,
  `timestampCompleted` datetime NOT NULL DEFAULT current_timestamp(),
  `exp` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`eventId`,`uuid`,`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `eventLocations`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `eventLocations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `locationId` int(11) NOT NULL,
  `gamePeriodId` int(11) NOT NULL,
  `type` int(11) NOT NULL,
  `exp` int(11) NOT NULL DEFAULT 0,
  `startDate` date NOT NULL,
  `endDate` date NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `eventPeriods`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `eventPeriods` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `periodOrdinal` int(11) NOT NULL,
  `startDate` date NOT NULL,
  `endDate` date NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `eventVms`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `eventVms` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `gamePeriodId` int(11) NOT NULL,
  `mapId` int(11) NOT NULL,
  `eventIds` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`eventIds`)),
  `exp` int(11) NOT NULL DEFAULT 0,
  `startDate` date NOT NULL,
  `endDate` date NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `gameEventPeriods`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `gameEventPeriods` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `game` varchar(32) NOT NULL,
  `periodId` int(11) NOT NULL,
  `enableVms` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `game` (`game`,`periodId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `gameLocations`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `gameLocations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `game` varchar(32) NOT NULL,
  `title` varchar(255) NOT NULL,
  `titleJP` varchar(255) NOT NULL DEFAULT '',
  `depth` int(11) NOT NULL DEFAULT 0,
  `minDepth` int(11) NOT NULL DEFAULT 0,
  `mapIds` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`mapIds`)),
  `secret` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `game` (`game`,`title`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `gamePlayerCounts`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `gamePlayerCounts` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `game` varchar(32) NOT NULL,
  `playerCount` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `game` (`game`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `parties`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `parties` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `game` varchar(32) NOT NULL,
  `owner` varchar(16) NOT NULL,
  `name` varchar(255) NOT NULL,
  `public` tinyint(1) DEFAULT 0,
  `pass` varchar(255) DEFAULT '',
  `theme` varchar(255) DEFAULT '',
  `description` text NOT NULL,
  PRIMARY KEY (`id`),
  KEY `game` (`game`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `partyMembers`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `partyMembers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `partyId` int(11) NOT NULL,
  `uuid` varchar(16) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `partyId` (`partyId`,`uuid`),
  KEY `uuid` (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `playerBadgePresets`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `playerBadgePresets` (
  `uuid` varchar(16) NOT NULL,
  `presetId` int(11) NOT NULL,
  `data` longtext NOT NULL,
  PRIMARY KEY (`uuid`,`presetId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `playerBadges`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `playerBadges` (
  `uuid` varchar(16) NOT NULL,
  `badgeId` varchar(128) NOT NULL,
  `timestampUnlocked` datetime NOT NULL DEFAULT current_timestamp(),
  `slotRow` int(11) NOT NULL DEFAULT 0,
  `slotCol` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`uuid`,`badgeId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `playerBlocks`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `playerBlocks` (
  `uuid` varchar(16) NOT NULL,
  `targetUuid` varchar(16) NOT NULL,
  `timestamp` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`uuid`,`targetUuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `playerEventLocationQueue`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `playerEventLocationQueue` (
  `game` varchar(32) NOT NULL,
  `date` date NOT NULL,
  `queueIndex` int(11) NOT NULL,
  `locationId` int(11) NOT NULL,
  PRIMARY KEY (`game`,`date`,`queueIndex`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `playerEventLocations`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `playerEventLocations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `locationId` int(11) NOT NULL,
  `gamePeriodId` int(11) NOT NULL,
  `uuid` varchar(16) NOT NULL,
  `startDate` date NOT NULL,
  `endDate` date NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `playerFriends`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `playerFriends` (
  `uuid` varchar(16) NOT NULL,
  `targetUuid` varchar(16) NOT NULL,
  `accepted` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`uuid`,`targetUuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `playerGameData`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `playerGameData` (
  `uuid` varchar(16) NOT NULL,
  `game` varchar(32) NOT NULL,
  `name` varchar(64) DEFAULT '',
  `systemName` varchar(255) DEFAULT '',
  `spriteName` varchar(255) DEFAULT '',
  `spriteIndex` int(11) DEFAULT 0,
  `online` tinyint(1) DEFAULT 0,
  `timestampLastActive` datetime DEFAULT current_timestamp(),
  `medalCountBronze` int(11) DEFAULT 0,
  `medalCountSilver` int(11) DEFAULT 0,
  `medalCountGold` int(11) DEFAULT 0,
  `medalCountPlatinum` int(11) DEFAULT 0,
  `medalCountDiamond` int(11) DEFAULT 0,
  `lastGlobalMsgId` varchar(64) DEFAULT NULL,
  `lastPartyMsgId` varchar(64) DEFAULT NULL,
  PRIMARY KEY (`uuid`,`game`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `playerGameLocations`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `playerGameLocations` (
  `uuid` varchar(16) NOT NULL,
  `locationId` int(11) NOT NULL,
  `timestamp` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`uuid`,`locationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `playerMinigameScores`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `playerMinigameScores` (
  `uuid` varchar(16) NOT NULL,
  `game` varchar(32) NOT NULL,
  `minigameId` varchar(64) NOT NULL,
  `score` int(11) NOT NULL,
  `timestampCompleted` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`uuid`,`game`,`minigameId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `playerModerationActions`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `playerModerationActions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `uuid` varchar(16) NOT NULL,
  `action` int(11) NOT NULL,
  `reason` text NOT NULL,
  `time` datetime NOT NULL DEFAULT current_timestamp(),
  `expiry` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `uuid` (`uuid`,`action`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `playerReports`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `playerReports` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `uuid` varchar(16) NOT NULL,
  `targetUuid` varchar(16) NOT NULL,
  `msgId` varchar(64) DEFAULT NULL,
  `game` varchar(32) NOT NULL,
  `reason` text NOT NULL,
  `originalMsg` text NOT NULL,
  `timestampReported` datetime DEFAULT current_timestamp(),
  `actionTaken` tinyint(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uuid` (`uuid`,`targetUuid`,`msgId`),
  KEY `targetUuid` (`targetUuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `playerScheduleFollows`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `playerScheduleFollows` (
  `uuid` varchar(16) NOT NULL,
  `scheduleId` int(11) NOT NULL,
  PRIMARY KEY (`uuid`,`scheduleId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `playerScreenshotLikes`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `playerScreenshotLikes` (
  `screenshotId` varchar(64) NOT NULL,
  `uuid` varchar(16) NOT NULL,
  PRIMARY KEY (`screenshotId`,`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `playerScreenshots`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `playerScreenshots` (
  `id` varchar(64) NOT NULL,
  `uuid` varchar(16) NOT NULL,
  `game` varchar(32) NOT NULL,
  `mapId` varchar(16) NOT NULL,
  `mapX` int(11) NOT NULL,
  `mapY` int(11) NOT NULL,
  `timestamp` datetime DEFAULT current_timestamp(),
  `public` tinyint(1) DEFAULT 0,
  `publicTimestamp` datetime DEFAULT NULL,
  `spoiler` tinyint(1) DEFAULT 0,
  `temp` tinyint(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `uuid` (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `playerTags`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `playerTags` (
  `uuid` varchar(16) NOT NULL,
  `name` varchar(255) NOT NULL,
  `timestampUnlocked` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`uuid`,`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `playerTimeTrials`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `playerTimeTrials` (
  `uuid` varchar(16) NOT NULL,
  `mapId` int(11) NOT NULL,
  `seconds` int(11) NOT NULL,
  `timestampCompleted` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`uuid`,`mapId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `players`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `players` (
  `uuid` varchar(16) NOT NULL,
  `ip` varchar(45) DEFAULT NULL,
  `rank` int(11) DEFAULT 0,
  `banned` tinyint(1) DEFAULT 0,
  `muted` tinyint(1) DEFAULT 0,
  PRIMARY KEY (`uuid`),
  KEY `ip` (`ip`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `pushSubscriptions`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pushSubscriptions` (
  `uuid` varchar(16) NOT NULL,
  `endpoint` varchar(700) NOT NULL,
  `p256dh` text NOT NULL,
  `auth` text NOT NULL,
  PRIMARY KEY (`uuid`,`endpoint`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `schedules`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `schedules` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `description` text NOT NULL,
  `ownerUuid` varchar(16) NOT NULL,
  `partyId` int(11) NOT NULL DEFAULT 0,
  `game` varchar(32) NOT NULL,
  `official` tinyint(1) DEFAULT 0,
  `recurring` tinyint(1) DEFAULT 0,
  `intervalValue` int(11) DEFAULT 0,
  `intervalType` varchar(16) DEFAULT '',
  `datetime` datetime NOT NULL,
  `systemName` varchar(255) DEFAULT '',
  `discord` varchar(255) DEFAULT '',
  `youtube` varchar(255) DEFAULT '',
  `twitch` varchar(255) DEFAULT '',
  `niconico` varchar(255) DEFAULT '',
  `openrec` varchar(255) DEFAULT '',
  `bilibili` varchar(255) DEFAULT '',
  PRIMARY KEY (`id`),
  KEY `game` (`game`,`datetime`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `wikiApiQueries`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `wikiApiQueries` (
  `game` varchar(32) NOT NULL,
  `action` varchar(64) NOT NULL,
  `query` varchar(512) NOT NULL,
  `response` longtext NOT NULL,
  `timestampExpired` datetime NOT NULL,
  PRIMARY KEY (`game`,`action`,`query`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

-- Dump completed on 2026-12-12 15:34:41
