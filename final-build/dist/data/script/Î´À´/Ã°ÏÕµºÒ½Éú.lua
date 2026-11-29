--description: Ã°ÏÕµºÒ½Éú
--author: yichuan
--date: 2004/6/10

function main(sel)

	tasks = 
	{
		{"§Õn bê biÓn","renwu1";show=0},
		{"Mua vËt phÈm","renwu3";show=1}
	}
	if (IsPlayerInsideWeapon(PlayerIndex)>0)then          --Éæ¼°ÈÎÎñ£¬ÓĞµÄ±äÉí×´Ì¬Ö»ÄÜ¿¿ÈÎÎñ½â³ı£¬¹ı³ÌÖĞ²»¿ÉÊ¹ÓÃ´«ËÍ
				tasks[1].show=1
	end;

	SayTask(11210,tasks)
end;

function no()
		CloseDialog()
end;

function  renwu1()
		MsgBox(11211,"shangan","no")
end;

function  renwu3()
		CloseDialog()
		Sale(1)
end;

function  shangan()
		local insideindex=IsPlayerInsideWeapon(PlayerIndex)    --»ñµÃÍæ¼ÒËùÔÚ´¬Ö»µÄ±àºÅ
		local mapid,x,y=GetWorldPos()
		if(mapid==54)then  --ÅîÀ³
				NewWorld(54,1755,3100)
		elseif(mapid==55)then--¶«å­
				NewWorld(55,1760,3120)
		elseif(mapid==56)then--·½ÕÉ
				NewWorld(56,1784,3120)
		end;
		CloseDialog()

		local  number=GetSiegeWeaponPlayerCount()--»ñµÃ´¬Ö»ÖĞ³Ë¿ÍµÄÊıÁ¿
		local  carriagenpcindex = GetSiegeWeaponNpcIndex(insideindex)--»ñµÃÍæ¼ÒËùÔÚ´¬Ö»µÄnpc±àºÅ
		local  name=PlayerIndex--¼ÇÂ¼Íæ¼Ò±àºÅ
		for i=1, number  do
				PlayerIndex=GetPlayerInSiegeWeapon(carriagenpcindex,i)--½«±¾´¬ËùÓĞÍæ¼ÒµÄÅĞ¶¨±àºÅÖÃ0
				SetTask(141,0)
		end;
		PlayerIndex=name--»Ö¸´Íæ¼Ò±àºÅ
		DeleteSiegeWeapon(insideindex) --É¾³ı´¬Ö»
		SetTask(143,0)
end;
