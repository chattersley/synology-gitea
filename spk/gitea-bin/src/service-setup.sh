# shellcheck shell=sh disable=SC2034
# spksrc sources this; it sets SERVICE_COMMAND and SVC_BACKGROUND for the
# generated start-stop-status, plus optional service_* hooks.
GITEA="${SYNOPKG_PKGDEST}/bin/gitea"
CFG_FILE="${SYNOPKG_PKGVAR}/conf.ini"
PATH="/var/packages/git/target/bin:/var/packages/Git/target/bin:/usr/local/bin:${PATH}"

ENV="PATH=${PATH} HOME=${SYNOPKG_PKGHOME} GITEA_WORK_DIR=${SHARE_PATH} GITEA_CUSTOM=${SHARE_PATH}/custom"

SERVICE_COMMAND="env ${ENV} ${GITEA} web --config ${CFG_FILE} --port ${SERVICE_PORT} --pid ${PID_FILE}"
SVC_BACKGROUND=y

service_postinst ()
{
    if [ "${SYNOPKG_PKG_STATUS}" = "INSTALL" ]; then
        IP=$(ip route get 1 2>/dev/null | awk '{print $(NF); exit}')

        sed -i \
            -e "s|@share_path@|${SHARE_PATH}|g" \
            -e "s|@ip_address@|${IP:-localhost}|g" \
            -e "s|@service_port@|${SERVICE_PORT}|g" \
            "${CFG_FILE}"

        mkdir -p \
            "${SHARE_PATH}/data" \
            "${SHARE_PATH}/log" \
            "${SHARE_PATH}/repositories" \
            "${SHARE_PATH}/lfs" \
            "${SHARE_PATH}/custom/conf"

        # Symlink conf into custom/ so Gitea's CustomPath resolution finds it
        ln -sf "${CFG_FILE}" "${SHARE_PATH}/custom/conf/app.ini"

        chown -R "${EFF_USER}:${EFF_GROUP}" "${SHARE_PATH}"
        chmod 750 "${SHARE_PATH}"
        chmod 640 "${CFG_FILE}"
    fi
}

# Called by post_upgrade before files are restored from ${TMP_DIR}
service_restore ()
{
    [ -f "${SYNOPKG_PKGVAR}/conf.ini" ] && cp -f "${SYNOPKG_PKGVAR}/conf.ini" "${TMP_DIR}/conf.ini.new"
}
