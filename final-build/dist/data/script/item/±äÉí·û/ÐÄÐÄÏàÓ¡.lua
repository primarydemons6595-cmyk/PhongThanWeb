--description: PolyMorph
--author: yichuan
--date: 2004/11/18
--modify: liuying

function  main(itemID)
	if ( GetMorphType()==364)or( GetMorphType()==3)or( GetMorphType()==420)or( GetMorphType()==419)then
		Msg2Player("ë tr¹ng th¸i nµy kh«ng thÓ sö dông biÕn th©n phï.")
	else
		PolyMorph(248,0,0,-1,1800)
		Msg2Player("B¹n biÕn thµnh t©m t©m t­¬ng ¸nh.")
		CostIBItem(itemID)
	end;
	CloseDialog()
end;

function  no()
	CloseDialog()
end;
