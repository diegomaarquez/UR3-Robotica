function RoboDK_gripper(apertura_mm, estado_agarre)

persistent RDK gripper cafetera ref_cafetera vaso ref_vaso ref_entrega

if isempty(RDK) || ~gripper.Valid() || ~vaso.Valid()
    RDK          = Robolink;
    gripper      = RDK.Item('RobotiQ 2F-140 Gripper (Mechanism)');
    cafetera     = RDK.Item('cafetera', RDK.ITEM_TYPE_OBJECT);
    ref_cafetera = RDK.Item('Referencia_Cafetera');
    vaso         = RDK.Item('vaso', RDK.ITEM_TYPE_OBJECT);
    ref_vaso     = RDK.Item('Referencia_Vaso');
    ref_entrega  = RDK.Item('Posicionar vaso');
end

gripper.setJoints(apertura_mm);

if estado_agarre == 1
    cafetera.setParentStatic(gripper);

elseif estado_agarre == 2
    cafetera.setParentStatic(ref_cafetera);

elseif estado_agarre == 3
    vaso.setParentStatic(gripper);

elseif estado_agarre == 4
    if ref_entrega.Valid()
        vaso.setParentStatic(ref_entrega);
    else
        vaso.setParentStatic(ref_vaso);
    end
end

end
