IF OBJECT_ID ( N'dbo.FS_ACS_DCMS_EVENTDESCRIPTION', N'FN' ) IS NOT NULL 
    DROP Function dbo.FS_ACS_DCMS_EVENTDESCRIPTION;
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

CREATE FUNCTION FS_ACS_DCMS_EVENTDESCRIPTION
(@EventID int, @SF char(1))
RETURNS nvarchar(1000)
AS
BEGIN
declare @Return nvarchar(1000)

select @Return = 
	CASE @EVENTID
		WHEN 528 
			THEN N'使用者已成功的登入電腦'
		WHEN 529 
			THEN N'登入失敗。嘗試以不明的使用者名稱，或已知使用者名稱與錯誤密碼登入。'

		WHEN 530 
			THEN N'登入失敗。使用者帳戶嘗試於允許的時間之外登入。'
		WHEN 531 
			THEN N'登入失敗。嘗試使用已停用的帳戶登入。'
		WHEN 532 
			THEN N'登入失敗。嘗試使用過期的帳戶登入。'
		WHEN 533 
			THEN N'登入失敗。不允許登入此電腦的使用者嘗試登入。'
		WHEN 534 
			THEN N'登入失敗。使用者嘗試以不允許的類型登入。'
		WHEN 535 
			THEN N'登入失敗。特定帳戶的密碼已過期。'
		WHEN 538 
			THEN N'使用者的登出程序已完成'
		WHEN 539 
			THEN N'登入失敗。嘗試登入時帳戶已鎖定。'
		
		WHEN 540 
			THEN N'使用者已成功的登入網路'
		WHEN 551 
			THEN N'使用者啟動了登出程序'

		WHEN 560 
			THEN 
				CASE @SF  WHEN 'F' THEN N'存取權授與已存在的物件失敗。' 
				ELSE N'將存取權授與已存在的物件。' 
				END
		WHEN 562 
			THEN  
				CASE @SF  WHEN 'F' THEN N'物件的控制碼關閉失敗。' 
				ELSE N'物件的控制碼已關閉。' 
				END
		WHEN 563 
			THEN 
				CASE @SF WHEN 'F' THEN N'嘗試開啟物件並刪除失敗。' 
				ELSE  N'嘗試開啟物件並刪除之。' 
				END
		WHEN 564 
			THEN  
				CASE @SF WHEN 'F' THEN N'刪除受保護的物件失敗。' 
				ELSE N'已刪除受保護的物件。' 
				END
		WHEN 565 THEN N'將存取權授與已存在的物件類型失敗。'
		WHEN 566 
			THEN N'發生一般物件操作。'
		WHEN 567 
			THEN  
				CASE @SF WHEN 'F' THEN N'使用與控制碼相關的使用權限失敗。' 
				ELSE N'已使用與控制碼相關的使用權限。'  
				END
		WHEN 568 THEN N'將存取權授與已存在的物件類型失敗。'
		WHEN 569 THEN N'[授權管理員] 中的資源管理員嘗試建立用戶端內容失敗。'
		WHEN 570 THEN N'用戶端嘗試存取物件失敗。'
		WHEN 571 THEN N'[授權管理員] 應用程式已刪除用戶端內容失敗。'
		WHEN 572 THEN N'系統管理員已初始化應用程式失敗。'
		
		WHEN 608 
			THEN N'已指派使用者權限。'	
		WHEN 609 
			THEN N'使用者權限已移除。'

		WHEN 612 
			THEN N'稽核原則已變更。'

		WHEN 624	
			THEN N'使用者帳戶已建立。'
		WHEN 626	
			THEN N'使用者帳戶已啟用。'
		WHEN 627	
			THEN N'使用者密碼已變更。'
		WHEN 628	
			THEN N'使用者密碼已設定。'
		WHEN 629	
			THEN N'使用者帳戶已停用。'

		WHEN 630	
			THEN N'使用者帳戶已刪除。'
		WHEN 631 
			THEN N'通用群組已建立。'
		WHEN 632 
			THEN N'已將成員加入通用群組。'
		WHEN 633 
			THEN N'已從通用群組移除成員。'
		WHEN 634 
			THEN N'通用群組已刪除。 '
		WHEN 635 
			THEN N'已建立新的本機群組。'
		WHEN 636 
			THEN N'已將成員加入本機群組。'
		WHEN 637 
			THEN N'已從本機群組移除成員。'
		WHEN 638 
			THEN N'本機群組已刪除。'
		WHEN 639 
			THEN N'本機群組帳戶已變更。'

		WHEN 641 
			THEN N'通用群組帳戶已變更。'
		WHEN 642 
			THEN N'使用者帳戶已變更。'	
		WHEN 643 
			THEN N'網域原則已修改。'
		WHEN 644 
			THEN N'已自動鎖定使用者帳戶。'
		WHEN 660 
			THEN N'已將成員加入安全性萬用群組'

		WHEN 4624 
			THEN N'使用者已成功的登入電腦'
		WHEN 4625 
			THEN N'An account failed to log on.'
		WHEN 4634 
			THEN N'帳戶已經登出'

		WHEN 4740 
			THEN N'A user account was locked out.'
		WHEN 4647 
			THEN N'使用者啟始登出'

		WHEN 4656 
			THEN  
				CASE @SF WHEN 'F' THEN N'A handle to an object was requested failed.' 
				ELSE N'A handle to an object was requested.'  
				END
		WHEN 4662 
			THEN N'已對物件執行操作。'

		WHEN 4720 
			THEN N'A user account was created.'
		WHEN 4722 
			THEN N'A user account was enabled.'
		WHEN 4723 
			THEN N'An attempt was made to change an account''s password.'
		WHEN 4724 
			THEN N'An attempt was made to reset an account''s password.'
		WHEN 4725 
			THEN N'A user account was disabled.'
		WHEN 4726 
			THEN N'A user account was deleted.'
		WHEN 4727 
			THEN N'A security-enabled global group was created.'
		WHEN 4728 
			THEN N'已新增成員到安全性啟用通用群組。'
		WHEN 4729 
			THEN N'已移除安全性啟用通用群組的成員。'

		WHEN 4730 
			THEN N'A security-enabled global group was deleted.'
		WHEN 4731 
			THEN N'A security-enabled local group was created.'
		WHEN 4732 
			THEN N'A member was added to a security-enabled local group.'
		WHEN 4733 
			THEN N'A member was removed from a security-enabled local group.'
		WHEN 4734 
			THEN N'A security-enabled local group was deleted.'
		WHEN 4735 
			THEN N'A security-enabled local group was changed.'
		WHEN 4737 
			THEN N'A security-enabled global group was changed.'
		WHEN 4738 
			THEN N'A user account was changed.'
		WHEN 4741
			THEN N'A Computer account was Created.'
		WHEN 4742
			THEN N'A Computer account was changed.'
		WHEN 4754 
			THEN N'A security-enabled universal group was created.'
		WHEN 4755 
			THEN N'A security-enabled universal group was changed.'
		WHEN 4756 
			THEN N'A member was added to a security-enabled universal group.'
		WHEN 4757 
			THEN N'A member was removed from a security-enabled universal group.'
		WHEN 4758 
			THEN N'A security-enabled universal group was deleted.'

		WHEN 4764 
			THEN N'A group''s type was changed.'
		WHEN 4765 
			THEN N'SID History was added to an account.'
		WHEN 4766 
			THEN N'An attempt to add SID History to an account failed.'
		WHEN 4767 
			THEN N'A user account was unlocked.'

		WHEN 4780 
			THEN N'The ACL was set on accounts which are members of administrators groups.'
		WHEN 4781 
			THEN N'The name of an account was changed:'

		WHEN 4794 
			THEN N'An attempt was made to set the Directory Services Restore Mode.'

		WHEN 5376 
			THEN N'Credential Manager credentials were backed up.'
		WHEN 5377 
			THEN N'Credential Manager credentials were restored from a backup.'

END
	return @Return
END
GO


GRANT EXECUTE ON dbo.FS_ACS_DCMS_EVENTDESCRIPTION TO AdtServer
GO
