# YNOLarp — legal drafts

**Internal review only. Not effective or ready to publish.** Complete all outstanding items with the operator before deployment. Drafted 2026-12-12 from repository code and maintainer-provided deployment output. Runtime settings have not been independently inspected.

## Draft privacy notice

### Who operates this service
YNOLarp is an independent, unofficial fan multiplayer project. Data controller: [insert confirmed legal name in the separately maintained deployment notice; intentionally omitted from the source repository to avoid publishing personal information in Git history]. Provisional privacy and support contact: truesomithd@gmail.com. [Confirm that the mailbox is monitored and complete the controller's contact details before publication.]

### Data and purposes
- Account username, unique identifier, password hash (bcrypt), IP address and login timestamps: account creation, authentication and service security.
- IP address, connection identifiers, moderation status and relevant logs: operating multiplayer, preventing abuse and investigating security incidents.
- Chat messages, online presence, friends and gameplay information: multiplayer and social functions. Information shared in chat may be visible to other users. Do not post personal or confidential information.
- Game saves: progress synchronization and recovery. Guest saves remain on the device according to the cloud-save client; pending account saves may also be cached locally. Account saves may be stored on the server and in backups.
- Cookies and local storage: the current account code sets an authentication cookie with a 12-hour lifetime, and the cloud-save client uses local storage for pending saves. Other storage used by the engine and upstream server must be checked before publishing.

The proposed legal bases are performance of the requested service for necessary account, multiplayer and save features (GDPR Article 6(1)(b), where applicable), and legitimate interests in security, abuse prevention and reliability (Article 6(1)(f), subject to assessment). Any processing required by law may use Article 6(1)(c) where applicable. These are proposed bases and must be confirmed for actual operations; consent is not a blanket basis for all processing.

### Recipients and hosting
Other players may see information shared through multiplayer or chat. Authorized operators and hosting providers may process information as necessary to run the service. The operator reported OVHcloud hosting in France on 2026-12-12. [Verify the contracting entity, data-center and backup locations against the account contract; confirm the applicable processor agreement, any external services such as Discord webhooks, and international transfers and safeguards.] Do not assert that analytics, advertising or third-party integrations are absent without checking deployment.

### Retention
The maintainer configured an hourly cleanup of chat messages older than 24 hours in the active database. Under normal operation, messages should therefore remain for approximately 24–25 hours, subject to service interruptions. The daily database and save backup job is configured to remove matching backup files older than 14 days after a successful backup. Deleted messages and other deleted records may therefore remain in backups temporarily. Both timers were reported enabled on 2026-12-12; the chat timer subsequently reported an execution at 16:00 UTC. Backup restoration and actual deletion outcomes remain to be verified. The backend source defaults to 50 MB per rotated log, six archived logs and a 28-day maximum age for archived logs; this is not a guaranteed maximum age for active log records or system journals. The maintainer reported no explicit logging section in the live configuration. [Confirm retention periods or criteria for accounts, IP/security logs, saves and moderation records; document request-driven deletion and backup restoration handling.] Keep information no longer than necessary for the stated purposes or applicable legal requirements.

### Your rights
Subject to applicable law, users can request access, correction, erasure, restriction, portability and object to processing. Where consent is used, it can be withdrawn. Contact the operator via the confirmed contact address. Users may complain to their competent data protection authority; in Romania, see [ANSPDCP](https://www.dataprotection.ro/). The operator should establish a process to verify and respond to requests without collecting excessive extra data. A read-only administrator data inventory has been deployed and tested. A permanent deletion workflow is not implemented; see ACCOUNT-ERASURE.md for the outstanding steps. Respond to rights requests without undue delay and ordinarily within one month, subject to the applicable GDPR Article 12 conditions.

### Security
The account code uses password hashing, signed authentication tokens and protective cookie attributes. No online service can guarantee absolute security. Use a unique password. [Confirm operational access controls, retention and incident procedures.]

### Required information and children
Registration requires a username and password. Declining to provide necessary information may prevent registered account features from functioning. The operator initially proposed an age limit of 18, then requested unobstructed entry with community rules displayed below gameplay, including a prohibition on NSFW and other adult discussion. This content rule is not an age eligibility rule. [Confirm the final eligibility policy, handling of minors and any data already collected, and whether automated decisions or profiling occur. Do not claim age verification or enforcement.]

## Draft terms of service and community rules

### About YNOLarp
YNOLarp is an independent, unofficial fan project, not affiliated with YNOproject, EasyRPG or the creator of Yume Nikki. These terms apply to use of the YNOLarp service, not to rights granted by applicable open-source licenses. [Confirm final age eligibility; the operator requested no mandatory age-confirmation screen.] [Insert confirmed operator identity and contact in the deployment notice, and confirm the effective date before publication.]

### Accounts and acceptable use
Keep your account credentials secure and do not impersonate others. Do not harass, threaten, discriminate against, stalk or share private information about others. Do not spam, distribute malicious links, steal accounts, disrupt the service, evade moderation or exploit security vulnerabilities against the service or other players. Report bugs privately to the operator; responsible security reporting is encouraged.

### Moderation
The service may mute or suspend accounts to address abuse, protect users and maintain service integrity. Actions should be proportionate. The proposed reporting and appeal contact is truesomithd@gmail.com. [Confirm that the mailbox is monitored, the review process and rules for temporary or permanent restrictions.]

### User content
Users remain responsible for content they submit and must have the rights necessary to share it. The service may process and display submitted content as required for the chosen multiplayer features and remove content that violates these rules or applicable law.

### Beta availability and saves
The service is experimental. Outages, bugs and changes may occur, and save synchronization can fail. Users should export important saves using Save Data. The operator may maintain or modify the service, subject to applicable law. Nothing here excludes liability or mandatory rights that cannot lawfully be excluded.

### Game content and software
Original game rights remain with their holders. Applicable open-source licenses continue to govern the covered software. These terms do not grant rights to redistribute the original game or restrict rights under the applicable software licenses. Review game-content permission and corresponding-source availability before public launch.

### Changes and contact
Publish an effective date and notify users of material changes appropriately. Provisional contact for support, moderation, copyright and privacy requests: truesomithd@gmail.com. [Confirm mailbox monitoring, applicable jurisdiction and mandatory user rights before publication.]

## Publication checklist

- Insert the separately confirmed operator identity into the deployment notice; verify the functioning support/privacy contact. Do not commit the operator's personal name to a repository intended for public distribution.
- Confirm hosting and actual integrations, data flows and any international transfers.
- Set and enforce retention/deletion rules, including backups.
- Confirm final age eligibility and moderation/appeals process. The proposed age gate is not to be deployed; the game displays community rules instead.
- Confirm legal bases, user request procedures and any required agreements.
- Verify game-content permissions and software source availability separately.
- Review applicable law before publishing; do not present this draft as a final compliant notice.

Reference: [GDPR, especially Articles 5, 6, 8, 12–22 and 28](https://eur-lex.europa.eu/eli/reg/2016/679/oj/eng/).
