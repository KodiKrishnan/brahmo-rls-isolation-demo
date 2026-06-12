def apply_user_context(cursor, user):

    cursor.execute(
        "SELECT set_config('app.current_org_id', %s, false)",
        (user.org_id,)
    )

    cursor.execute(
        "SELECT set_config('app.current_role', %s, false)",
        (user.role,)
    )

    cursor.execute(
        "SELECT set_config('app.current_department', %s, false)",
        (user.department,)
    )

    cursor.execute(
        "SELECT set_config('app.current_ceiling', %s, false)",
        (str(user.ceiling),)
    )

    cursor.execute(
        "SELECT set_config('app.current_clearance', %s, false)",
        (user.clearance,)
    )