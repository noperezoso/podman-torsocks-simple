FROM alpine:latest

RUN apk --no-cache add lyrebird tor

USER tor

ENTRYPOINT ["/usr/bin/tor", "--ClientTransportPlugin", "snowflake,obfs4,webtunnel exec /usr/bin/lyrebird", "--UseBridges", "1"]

CMD ["--SocksPort", "0.0.0.0:9050"]
